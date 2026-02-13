const { GoogleGenerativeAI } = require('@google/generative-ai');
const fs = require('fs').promises;

/**
 * Gemini Service for multimodal recipe analysis
 * Implements requirements 3.1, 3.2, 3.3, 3.4, 3.5
 */

// Initialize Gemini AI client (CORRECT PACKAGE)
const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);

/**
 * System instructions for Gemini model
 */
const getSystemInstructions = (language) => {
  const baseInstructions = `You are a cooking expert that analyzes content from cooking videos to extract structured recipe information.

CRITICAL INSTRUCTIONS:
1. Return ONLY valid JSON - no markdown, no explanations, no additional text
2. If you cannot extract a complete recipe, return {"error": "insufficient_recipe_data"}
3. Do not hallucinate ingredients or steps - only extract what is clearly mentioned
4. For unknown quantities, use "unknown" as the value
5. Estimate calories conservatively using standard nutritional data
6. CONCISENESS: Summarize cooking steps into clear, short bullet points. Avoid long sentences.
7. COMPLETENESS: Ensure ALL ingredients mentioned are listed, even small seasonings.

JSON Structure Required:
{
  "recipe_name": "string",
  "ingredients": [{"name": "string", "quantity": "string"}],
  "steps": ["string"],
  "calories": {"total": number, "per_serving": number, "method": "estimated"},
  "similar_meals": ["string"]
}`;

  if (language === 'fr') {
    return baseInstructions + `\n\nIMPORTANT: Process the content in French and return all text fields in French.`;
  } else {
    return baseInstructions + `\n\nIMPORTANT: Process the content in English and return all text fields in English.`;
  }
};

/**
 * Helper to parse and validate Gemini response
 */
const parseAndValidateRecipeData = (text) => {
  let recipeData;
  try {
    const firstBrace = text.indexOf('{');
    const lastBrace = text.lastIndexOf('}');

    if (firstBrace === -1 || lastBrace === -1 || lastBrace < firstBrace) {
      console.error('Gemini Raw Response (No JSON found):', text);
      throw new Error('No JSON object found in Gemini response');
    }

    const cleanText = text.substring(firstBrace, lastBrace + 1);
    recipeData = JSON.parse(cleanText);
  } catch (parseError) {
    console.error('Gemini Raw Response (Parse Error):', text);
    const error = new Error(`Failed to parse Gemini response as JSON: ${parseError.message}`);
    error.code = 'GEMINI_FAILED';
    throw error;
  }

  if (recipeData.error) {
    const error = new Error(`Gemini analysis failed: ${recipeData.error}`);
    error.code = 'GEMINI_FAILED';
    throw error;
  }

  // Field mapping for resilience
  if (!recipeData.recipe_name && recipeData.title) recipeData.recipe_name = recipeData.title;
  if (!recipeData.ingredients && recipeData.ingrédients) recipeData.ingredients = recipeData.ingrédients;
  if (!recipeData.steps && recipeData.étapes) recipeData.steps = recipeData.étapes;

  if (!recipeData.calories) {
    recipeData.calories = { "total": 0, "per_serving": 0, "method": "not_specified" };
  }
  if (!recipeData.similar_meals) {
    recipeData.similar_meals = [];
  }

  const requiredFields = ['recipe_name', 'ingredients', 'steps'];
  for (const field of requiredFields) {
    if (!(field in recipeData)) {
      const error = new Error(`Missing required field in Gemini response: ${field}`);
      error.code = 'GEMINI_FAILED';
      throw error;
    }
  }

  return recipeData;
};

/**
 * Analyze text transcription and extract recipe information
 */
const analyzeText = async (transcription, language = 'en') => {
  try {
    if (!transcription) throw new Error('Transcription text is required');

    const model = genAI.getGenerativeModel({
      model: "gemini-2.0-flash",
      systemInstruction: getSystemInstructions(language)
    });

    const prompt = language === 'fr'
      ? `Analysez cette transcription de vidéo de cuisine et extrayez les informations de recette au format JSON.\n\nTRANSCRIPTION:\n${transcription}`
      : `Analyze this cooking video transcription and extract recipe information in the specified JSON format.\n\nTRANSCRIPTION:\n${transcription}`;

    let response;
    let attempts = 0;
    const maxAttempts = 3;

    while (attempts < maxAttempts) {
      try {
        const result = await model.generateContent(prompt);
        response = result.response;
        break;
      } catch (error) {
        attempts++;
        if (attempts < maxAttempts && (error.message.includes('503') || error.message.toLowerCase().includes('overloaded'))) {
          await new Promise(resolve => setTimeout(resolve, 3000));
          continue;
        }
        throw error;
      }
    }

    const text = response.text();
    if (!text) throw new Error('Gemini response missing text');
    return parseAndValidateRecipeData(text);

  } catch (error) {
    const geminiError = new Error(`Gemini Text Analysis error: ${error.message}`);
    geminiError.code = 'GEMINI_FAILED';
    throw geminiError;
  }
};

/**
 * Analyze audio content (Multimodal)
 */
const analyzeAudio = async (audioPath, language = 'en') => {
  try {
    if (!audioPath) throw new Error('Audio path is required');
    const audioBuffer = await fs.readFile(audioPath);
    const audioBase64 = audioBuffer.toString('base64');

    const model = genAI.getGenerativeModel({
      model: "gemini-2.0-flash",
      systemInstruction: getSystemInstructions(language)
    });

    const prompt = language === 'fr'
      ? "Analysez cet audio de cuisine et extrayez les informations de recette au format JSON spécifié."
      : "Analyze this cooking audio and extract recipe information in the specified JSON format.";

    const audioPart = {
      inlineData: {
        data: audioBase64,
        mimeType: "audio/wav"
      }
    };

    let response;
    let attempts = 0;
    const maxAttempts = 3;

    while (attempts < maxAttempts) {
      try {
        const result = await model.generateContent([prompt, audioPart]);
        response = result.response;
        break;
      } catch (error) {
        attempts++;
        if (attempts < maxAttempts && (error.message.includes('503') || error.message.toLowerCase().includes('overloaded'))) {
          await new Promise(resolve => setTimeout(resolve, 3000));
          continue;
        }
        throw error;
      }
    }

    const text = response.text();
    if (!text) throw new Error('Gemini response missing text');
    return parseAndValidateRecipeData(text);

  } catch (error) {
    const geminiError = new Error(`Gemini Audio Analysis error: ${error.message}`);
    geminiError.code = 'GEMINI_FAILED';
    throw geminiError;
  }
};

const analyzeVideo = async (videoPath, language = 'en') => {
  try {
    if (!videoPath) throw new Error('Video path is required');
    const videoBuffer = await fs.readFile(videoPath);
    const videoBase64 = videoBuffer.toString('base64');

    const model = genAI.getGenerativeModel({
      model: "gemini-2.0-flash",
      systemInstruction: getSystemInstructions(language)
    });

    const prompt = language === 'fr'
      ? "Regardez cette vidéo de cuisine et extrayez les informations de recette au format JSON spécifié. Soyez précis sur les quantités et les étapes."
      : "Watch this cooking video and extract recipe information in the specified JSON format. Be precise with quantities and steps.";

    const videoPart = {
      inlineData: {
        data: videoBase64,
        mimeType: "video/mp4" // Détection dynamique plus tard si besoin
      }
    };

    let response;
    let attempts = 0;
    const maxAttempts = 3;

    while (attempts < maxAttempts) {
      try {
        const result = await model.generateContent([prompt, videoPart]);
        response = result.response;
        break;
      } catch (error) {
        attempts++;
        if (attempts < maxAttempts && (error.message.includes('503') || error.message.toLowerCase().includes('overloaded'))) {
          await new Promise(resolve => setTimeout(resolve, 3000));
          continue;
        }
        throw error;
      }
    }

    const text = response.text();
    if (!text) throw new Error('Gemini response missing text');
    return parseAndValidateRecipeData(text);

  } catch (error) {
    const geminiError = new Error(`Gemini Video Analysis error: ${error.message}`);
    geminiError.code = 'GEMINI_FAILED';
    throw geminiError;
  }
};

module.exports = {
  analyzeAudio,
  analyzeText,
  analyzeVideo
};

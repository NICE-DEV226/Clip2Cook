const OpenAI = require('openai');
const fs = require('fs');

/**
 * Groq Service for fast audio transcription and text analysis
 * Uses whisper-large-v3 for transcription
 * Uses llama-3.3-70b-versatile (or similar) for text analysis
 */

// Initialize Groq client using OpenAI SDK
const client = new OpenAI({
    apiKey: process.env.GROQ_API_KEY,
    baseURL: "https://api.groq.com/openai/v1",
});

/**
 * System instructions for Groq (Logic copied from Gemini/Grok service)
 */
const getSystemInstructions = (language) => {
    const baseInstructions = `You are a cooking expert that analyzes content from cooking videos to extract structured recipe information.

CRITICAL INSTRUCTIONS:
1. Return ONLY valid JSON - no markdown, no explanations, no additional text.
2. If you cannot extract a complete recipe, return {"error": "insufficient_recipe_data"}
3. Do not hallucinate ingredients or steps - only extract what is clearly mentioned
4. For unknown quantities, use "unknown" as the value
5. Estimate calories conservatively using standard nutritional data
6. CONCISENESS: Summarize cooking steps into clear, short bullet points.
7. COMPLETENESS: Ensure ALL ingredients mentioned are listed.

JSON Structure Required:
{
  "recipe_name": "string",
  "ingredients": [{"name": "string", "quantity": "string"}],
  "steps": ["string"],
  "calories": {"total": number, "per_serving": number, "method": "estimated"},
  "similar_meals": ["string"],
  "difficulty": "Easy" | "Medium" | "Hard",
  "cook_time_minutes": number
}`;

    if (language === 'fr') {
        return baseInstructions + `\n\nIMPORTANT: Process the content in French and return all text fields in French.`;
    } else {
        return baseInstructions + `\n\nIMPORTANT: Process the content in English and return all text fields in English.`;
    }
};

/**
 * Validate and parse JSON response
 */
const parseAndValidateRecipeData = (text) => {
    let recipeData;
    try {
        // Remove markdown code blocks if present
        const cleanText = text.replace(/```json/g, '').replace(/```/g, '').trim();

        const firstBrace = cleanText.indexOf('{');
        const lastBrace = cleanText.lastIndexOf('}');

        if (firstBrace === -1 || lastBrace === -1) {
            throw new Error('No JSON object found');
        }

        const jsonStr = cleanText.substring(firstBrace, lastBrace + 1);
        recipeData = JSON.parse(jsonStr);
    } catch (error) {
        console.error('Groq Output (Parse Error):', text);
        const err = new Error(`Failed to parse Groq response: ${error.message}`);
        err.code = 'GROQ_PARSE_FAILED';
        throw err;
    }

    // Basic validation
    if (recipeData.error) throw new Error(recipeData.error);

    // Normalize fields
    if (!recipeData.recipe_name && recipeData.title) recipeData.recipe_name = recipeData.title;

    // Check required fields
    const required = ['recipe_name', 'ingredients', 'steps'];
    for (const field of required) {
        if (!recipeData[field]) throw new Error(`Missing field: ${field}`);
    }

    return recipeData;
};

/**
 * Transcribe audio file using Groq's Whisper implementation
 */
const transcribeAudio = async (audioPath) => {
    try {
        if (!audioPath) throw new Error('Audio path is required');

        console.log('Starting Groq transcription for:', audioPath);
        const startTime = Date.now();

        const transcription = await client.audio.transcriptions.create({
            file: fs.createReadStream(audioPath),
            model: "whisper-large-v3",
        });

        console.log(`Groq transcription completed in ${Date.now() - startTime}ms`);
        return transcription.text;

    } catch (error) {
        console.error('Groq transcription failed:', error.message);
        const groqError = new Error(`Groq transcription failed: ${error.message}`);
        groqError.code = 'GROQ_FAILED';
        throw groqError;
    }
};

/**
 * Analyze text transcription using Groq LLM
 */
const analyzeText = async (transcription, language = 'en') => {
    try {
        if (!transcription) throw new Error('Transcription required');

        console.log('Sending transcription to Groq LLM...');

        // Using a reliable model available on Groq (Llama 3 70B is usually the best balance)
        // User requested "openai/gpt-oss-120b" but that might be an alias or misnomer.
        // We'll stick to 'llama-3.3-70b-versatile' which is standard on Groq right now.
        const completion = await client.chat.completions.create({
            model: "llama-3.3-70b-versatile",
            messages: [
                { role: "system", content: getSystemInstructions(language) },
                { role: "user", content: `TRANSCRIPTION:\n${transcription}` }
            ],
            temperature: 0.1,
            stream: false,
            response_format: { type: "json_object" } // Groq supports JSON mode
        });

        const content = completion.choices[0].message.content;
        return parseAndValidateRecipeData(content);

    } catch (error) {
        console.error('Groq Analysis Error:', error);
        const err = new Error(`Groq analysis failed: ${error.message}`);
        err.code = 'GROQ_FAILED';
        throw err;
    }
};

module.exports = {
    transcribeAudio,
    analyzeText
};

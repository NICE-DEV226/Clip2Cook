/**
 * Video Controller - Flutter Optimized
 * Handles HTTP requests for video analysis endpoints
 */

const { analyzeVideo: analyzeVideoService } = require('../services/analyzeVideo.service');
const userService = require('../services/user.service');
const { v4: uuidv4 } = require('uuid');
const fs = require('fs').promises;
const fsSync = require('fs');
const path = require('path');
const { pipeline } = require('stream/promises');

const ERROR_STATUS_MAP = {
  'INVALID_URL': 400,
  'VIDEO_UNAVAILABLE': 404,
  'DOWNLOAD_FAILED': 502,
  'AUDIO_EXTRACTION_FAILED': 500,
  'GROQ_FAILED': 502,
  'GEMINI_FAILED': 502,
  'INVALID_JSON': 500,
  'TIMEOUT': 504,
  'QUOTA_EXCEEDED': 402,
  'RATE_LIMIT_EXCEEDED': 429
};

/**
 * POST /api/v1/analyze-video (Flutter-compatible - URL based)
 */
const analyzeVideo = async (request, reply) => {
  const requestId = uuidv4();
  const startTime = Date.now();

  try {
    const { video_url, language = 'en' } = request.body;
    const userId = request.validatedUserId || request.headers['x-user-id'];

    if (!video_url) {
      throw { code: 'INVALID_URL', message: 'Video URL is required' };
    }

    request.log.info({ requestId, userId, video_url }, 'Starting URL-based video analysis');

    // Call Pipeline Service (Hybrid: Whisper + Gemini/Groq)
    const recipeData = await analyzeVideoService(video_url, language);
    const processingTime = Date.now() - startTime;

    // Track usage in Supabase
    await userService.trackUsage(userId);
    const quotaInfo = await userService.getQuotaInfo(userId);

    // Transform to Flutter format
    const flutterRecipe = transformToFlutterFormat(recipeData, video_url);

    return {
      success: true,
      data: {
        recipe: flutterRecipe,
        analysis: {
          processing_time_ms: processingTime,
          confidence_score: calculateConfidenceScore(recipeData),
          language_detected: language,
          video_url: video_url
        }
      },
      meta: {
        request_id: requestId,
        timestamp: new Date().toISOString(),
        processing_time_ms: processingTime,
        quota_remaining: quotaInfo.remaining
      }
    };

  } catch (error) {
    const processingTime = Date.now() - startTime;
    const statusCode = ERROR_STATUS_MAP[error.code] || 500;

    // Flutter friendly error message
    const language = request.body?.language || 'en';
    const errorMessage = getFlutterFriendlyErrorMessage(error.code || 'UNKNOWN_ERROR', language);

    reply.status(statusCode).send({
      success: false,
      error: {
        code: error.code || 'ANALYSIS_FAILED',
        message: errorMessage,
        details: error.message
      },
      meta: {
        request_id: requestId,
        timestamp: new Date().toISOString(),
        processing_time_ms: processingTime
      }
    });
  }
};

/**
 * POST /api/v1/upload (Video upload + Auto-analyze)
 */
const uploadAndAnalyze = async (request, reply) => {
  const requestId = uuidv4();
  const startTime = Date.now();
  const tempDir = path.join(__dirname, '../../temp/uploads');

  // Ensure temp dir exists
  try {
    await fs.mkdir(tempDir, { recursive: true });
  } catch (err) { }

  let tempFilePath = null;

  try {
    const data = await request.file();
    if (!data) {
      throw { code: 'NO_FILE', message: 'No file uploaded' };
    }

    const { language = 'en' } = request.query; // Language can be passed in query
    const userId = request.validatedUserId || request.headers['x-user-id'];

    tempFilePath = path.join(tempDir, `${requestId}_${data.filename}`);
    const stream = fsSync.createWriteStream(tempFilePath);
    await pipeline(data.file, stream);

    request.log.info({ requestId, userId, filename: data.filename }, 'Video uploaded, starting analysis');

    // Call Gemini Video Analysis
    const { analyzeVideo: geminiAnalyzeVideo } = require('../services/gemini.service');
    const recipeData = await geminiAnalyzeVideo(tempFilePath, language);
    const processingTime = Date.now() - startTime;

    // Track usage in Supabase
    await userService.trackUsage(userId);
    const quotaInfo = await userService.getQuotaInfo(userId);

    // Transform
    const flutterRecipe = transformToFlutterFormat(recipeData, 'local_upload');

    // Clean up
    await fs.unlink(tempFilePath).catch(err => console.error('Failed to delete temp file:', err));

    return {
      success: true,
      data: {
        recipe: flutterRecipe,
        analysis: {
          processing_time_ms: processingTime,
          confidence_score: calculateConfidenceScore(recipeData),
          language_detected: language,
          video_url: 'local_upload'
        }
      },
      meta: {
        request_id: requestId,
        timestamp: new Date().toISOString(),
        processing_time_ms: processingTime,
        quota_remaining: quotaInfo.remaining
      }
    };

  } catch (error) {
    if (tempFilePath) {
      await fs.unlink(tempFilePath).catch(() => { });
    }

    const processingTime = Date.now() - startTime;
    const statusCode = ERROR_STATUS_MAP[error.code] || 500;

    reply.status(statusCode).send({
      success: false,
      error: {
        code: error.code || 'UPLOAD_FAILED',
        message: error.message || 'Failed to process uploaded video'
      },
      meta: {
        request_id: requestId,
        timestamp: new Date().toISOString(),
        processing_time_ms: processingTime
      }
    });
  }
};

/**
 * Transform backend recipe format to Flutter RecipeModel format
 */
function transformToFlutterFormat(recipeData, videoUrl) {
  // Extract ingredients with quantities
  const ingredients = recipeData.ingredients.map(ing => {
    if (ing.quantity && ing.quantity !== 'unknown') {
      return `${ing.quantity} ${ing.name}`;
    }
    return ing.name;
  });

  // Estimate cooking time from steps (rough heuristic)
  const estimatedCookTime = estimateCookingTime(recipeData.steps);

  return {
    id: uuidv4(), // Generate unique ID for Flutter
    title: recipeData.recipe_name,
    description: `Recipe extracted from video using AI analysis. Contains ${recipeData.ingredients.length} ingredients and ${recipeData.steps.length} steps.`,
    imageUrl: generateRecipeImageUrl(recipeData.recipe_name), // Placeholder or AI-generated
    cookTime: estimatedCookTime,
    prepTime: Math.max(10, Math.floor(estimatedCookTime * 0.3)), // Estimate prep time
    difficulty: estimateDifficulty(recipeData.steps, recipeData.ingredients),
    origin: 'International', // Default, could be enhanced with AI
    ingredients: ingredients,
    instructions: recipeData.steps,
    rating: 4.0, // Default rating for AI-generated recipes
    servings: estimateServings(recipeData.ingredients),
    dietaryTags: extractDietaryTags(recipeData.ingredients),
    category: categorizeRecipe(recipeData.recipe_name, recipeData.ingredients),
    isAiGenerated: true,
    isBookmarked: false,
    isFavorite: false,
    videoUrl: videoUrl,
    createdAt: new Date().toISOString(),
    // Nutrition from backend
    calories: recipeData.calories?.total || null,
    protein: recipeData.calories?.total ? `${Math.round(recipeData.calories.total * 0.15 / 4)}g` : null,
    fat: recipeData.calories?.total ? `${Math.round(recipeData.calories.total * 0.30 / 9)}g` : null,
    carbs: recipeData.calories?.total ? `${Math.round(recipeData.calories.total * 0.55 / 4)}g` : null,
  };
}

/**
 * Helper functions for recipe transformation
 */
function estimateCookingTime(steps) {
  // Simple heuristic based on cooking keywords
  let totalTime = 0;
  const timeKeywords = {
    'bake': 30, 'roast': 45, 'simmer': 20, 'boil': 15,
    'fry': 10, 'sauté': 8, 'grill': 15, 'steam': 12
  };

  steps.forEach(step => {
    const lowerStep = step.toLowerCase();
    Object.entries(timeKeywords).forEach(([keyword, time]) => {
      if (lowerStep.includes(keyword)) {
        totalTime += time;
      }
    });
  });

  return Math.max(totalTime, 15); // Minimum 15 minutes
}

function estimateDifficulty(steps, ingredients) {
  const stepCount = steps.length;
  const ingredientCount = ingredients.length;

  if (stepCount <= 3 && ingredientCount <= 5) return 'Easy';
  if (stepCount <= 6 && ingredientCount <= 10) return 'Medium';
  return 'Hard';
}

function estimateServings(ingredients) {
  // Simple heuristic based on ingredient quantities
  const meatIngredients = ingredients.filter(ing =>
    ing.name.toLowerCase().includes('chicken') ||
    ing.name.toLowerCase().includes('beef') ||
    ing.name.toLowerCase().includes('pork')
  );

  if (meatIngredients.length > 0) {
    // Try to extract quantity from meat ingredients
    const meatQuantity = meatIngredients[0].quantity;
    if (meatQuantity && meatQuantity.includes('kg')) {
      const kg = parseFloat(meatQuantity);
      return Math.max(Math.round(kg * 4), 2); // ~250g per person
    }
  }

  return 4; // Default serving size
}

function extractDietaryTags(ingredients) {
  const tags = [];
  const ingredientNames = ingredients.map(ing => ing.name.toLowerCase()).join(' ');

  if (!ingredientNames.includes('meat') &&
    !ingredientNames.includes('chicken') &&
    !ingredientNames.includes('beef') &&
    !ingredientNames.includes('pork')) {
    tags.push('Vegetarian');
  }

  if (!ingredientNames.includes('dairy') &&
    !ingredientNames.includes('milk') &&
    !ingredientNames.includes('cheese') &&
    !ingredientNames.includes('butter')) {
    tags.push('Dairy-Free');
  }

  return tags;
}

function categorizeRecipe(recipeName, ingredients) {
  const name = recipeName.toLowerCase();
  const ingredientNames = ingredients.map(ing => ing.name.toLowerCase()).join(' ');

  if (name.includes('dessert') || name.includes('cake') || name.includes('cookie')) {
    return 'Dessert';
  }
  if (name.includes('soup') || ingredientNames.includes('broth')) {
    return 'Soup';
  }
  if (name.includes('salad')) {
    return 'Salad';
  }
  if (name.includes('breakfast') || name.includes('pancake')) {
    return 'Breakfast';
  }

  return 'Main Course';
}

function generateRecipeImageUrl(recipeName) {
  // Use a placeholder service or return a default image
  const encodedName = encodeURIComponent(recipeName);
  return `https://via.placeholder.com/400x300/FF6B6B/FFFFFF?text=${encodedName}`;
  // Alternative: Use Unsplash API
  // return `https://source.unsplash.com/400x300/?${encodedName.replace(/\s+/g, ',')}`;
}

/**
 * Calculate confidence score based on recipe completeness
 */
function calculateConfidenceScore(recipeData) {
  let score = 0;

  // Recipe name exists and meaningful
  if (recipeData.recipe_name && recipeData.recipe_name.length > 3) score += 0.2;

  // Has ingredients with quantities
  const ingredientsWithQuantity = recipeData.ingredients.filter(i =>
    i.quantity && i.quantity !== 'unknown'
  );
  score += Math.min(ingredientsWithQuantity.length / recipeData.ingredients.length, 1) * 0.3;

  // Has detailed steps
  if (recipeData.steps.length >= 3) score += 0.2;
  if (recipeData.steps.some(step => step.length > 20)) score += 0.1;

  // Has calorie information
  if (recipeData.calories.total > 0) score += 0.1;

  // Has similar meals
  if (recipeData.similar_meals.length >= 3) score += 0.1;

  return Math.round(score * 100) / 100; // Round to 2 decimals
}

/**
 * Get user-friendly error messages for Flutter
 */
function getFlutterFriendlyErrorMessage(errorCode, language) {
  const messages = {
    fr: {
      'INVALID_URL': 'Cette URL de vidéo n\'est pas supportée. Utilisez YouTube ou TikTok.',
      'VIDEO_UNAVAILABLE': 'Cette vidéo n\'est pas accessible. Vérifiez qu\'elle est publique.',
      'DOWNLOAD_FAILED': 'Impossible de télécharger la vidéo. Réessayez plus tard.',
      'AUDIO_EXTRACTION_FAILED': 'Erreur lors du traitement de la vidéo.',
      'GROQ_FAILED': 'Erreur de transcription audio. Réessayez dans quelques minutes.',
      'GEMINI_FAILED': 'Erreur d\'analyse IA. Réessayez dans quelques minutes.',
      'TIMEOUT': 'Le traitement prend trop de temps. Essayez avec une vidéo plus courte.',
      'QUOTA_EXCEEDED': 'Limite d\'analyses atteinte. Passez au plan premium.',
      'RATE_LIMIT_EXCEEDED': 'Trop de requêtes. Attendez une minute.'
    },
    en: {
      'INVALID_URL': 'This video URL is not supported. Please use YouTube or TikTok.',
      'VIDEO_UNAVAILABLE': 'This video is not accessible. Make sure it\'s public.',
      'DOWNLOAD_FAILED': 'Failed to download video. Please try again later.',
      'AUDIO_EXTRACTION_FAILED': 'Error processing the video.',
      'GROQ_FAILED': 'Audio transcription error. Please try again in a few minutes.',
      'GEMINI_FAILED': 'AI analysis error. Please try again in a few minutes.',
      'TIMEOUT': 'Processing is taking too long. Try with a shorter video.',
      'QUOTA_EXCEEDED': 'Analysis limit reached. Upgrade to premium.',
      'RATE_LIMIT_EXCEEDED': 'Too many requests. Please wait a minute.'
    }
  };

  return messages[language]?.[errorCode] || messages.en[errorCode] || 'An unexpected error occurred';
}

module.exports = {
  analyzeVideo,
  uploadAndAnalyze
};
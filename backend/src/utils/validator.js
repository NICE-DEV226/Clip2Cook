/**
 * Validator Utility
 * Provides validation functions for recipe data, URLs, and language parameters
 */

/**
 * Validates recipe JSON structure according to requirements 4.1-4.5
 * @param {any} recipe - Recipe object to validate
 * @returns {boolean} - True if valid, false otherwise
 */
const validateRecipe = (recipe) => {
  // Check if recipe is an object
  if (!recipe || typeof recipe !== 'object') {
    return false;
  }

  // Requirement 4.1: Validate all required fields are present
  const requiredFields = ['recipe_name', 'ingredients', 'steps', 'calories', 'similar_meals'];
  for (const field of requiredFields) {
    if (!(field in recipe)) {
      return false;
    }
  }

  // Validate recipe_name is a non-empty string
  if (typeof recipe.recipe_name !== 'string' || recipe.recipe_name.trim() === '') {
    return false;
  }

  // Requirement 4.2: Validate ingredients array contains objects with "name" and "quantity" properties
  if (!Array.isArray(recipe.ingredients)) {
    return false;
  }
  for (const ingredient of recipe.ingredients) {
    if (!ingredient || typeof ingredient !== 'object') {
      return false;
    }
    if (typeof ingredient.name !== 'string' || ingredient.name.trim() === '') {
      return false;
    }
    if (typeof ingredient.quantity !== 'string') {
      return false;
    }
  }

  // Requirement 4.3: Validate steps array contains non-empty strings
  if (!Array.isArray(recipe.steps)) {
    return false;
  }
  for (const step of recipe.steps) {
    if (typeof step !== 'string' || step.trim() === '') {
      return false;
    }
  }

  // Requirement 4.4: Validate calories object contains "total", "per_serving", and "method" properties
  if (!recipe.calories || typeof recipe.calories !== 'object') {
    return false;
  }
  const requiredCalorieFields = ['total', 'per_serving', 'method'];
  for (const field of requiredCalorieFields) {
    if (!(field in recipe.calories)) {
      return false;
    }
  }
  // Validate calorie numbers
  if (typeof recipe.calories.total !== 'number' || recipe.calories.total < 0) {
    return false;
  }
  if (typeof recipe.calories.per_serving !== 'number' || recipe.calories.per_serving < 0) {
    return false;
  }
  if (typeof recipe.calories.method !== 'string' || recipe.calories.method.trim() === '') {
    return false;
  }

  // Validate similar_meals is an array of strings
  if (!Array.isArray(recipe.similar_meals)) {
    return false;
  }
  for (const meal of recipe.similar_meals) {
    if (typeof meal !== 'string') {
      return false;
    }
  }

  return true;
};

/**
 * Validates URL format for YouTube and TikTok according to requirement 6.4
 * @param {string} url - URL to validate
 * @returns {boolean} - True if valid YouTube or TikTok URL, false otherwise
 */
const validateUrl = (url) => {
  if (typeof url !== 'string' || url.trim() === '') {
    return false;
  }

  let formattedUrl = url.trim();
  if (!formattedUrl.startsWith('http://') && !formattedUrl.startsWith('https://')) {
    formattedUrl = 'https://' + formattedUrl;
  }

  try {
    const urlObj = new URL(formattedUrl);
    const hostname = urlObj.hostname.toLowerCase();

    // YouTube hostname patterns
    const isYoutube = hostname.includes('youtube.com') || hostname.includes('youtu.be');

    // TikTok hostname patterns
    const isTiktok = hostname.includes('tiktok.com');

    if (isYoutube || isTiktok) {
      return true;
    }

    return false;
  } catch (error) {
    // Fallback regex for very loose validation if URL constructor fails
    const looseRegex = /^(https?:\/\/)?(www\.)?(youtube\.com|youtu\.be|tiktok\.com|vm\.tiktok\.com)\/.+$/i;
    return looseRegex.test(formattedUrl);
  }
};

/**
 * Validates language parameter according to requirement 6.5
 * @param {string} language - Language code to validate
 * @returns {boolean} - True if valid language ("fr" or "en"), false otherwise
 */
const validateLanguage = (language) => {
  if (typeof language !== 'string') {
    return false;
  }

  const validLanguages = ['fr', 'en'];
  return validLanguages.includes(language.toLowerCase());
};

module.exports = {
  validateRecipe,
  validateUrl,
  validateLanguage
};
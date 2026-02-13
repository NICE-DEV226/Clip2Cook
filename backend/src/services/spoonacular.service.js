const axios = require('axios');
require('dotenv').config();

const API_KEY = process.env.SPOONACULAR_API_KEY;
const BASE_URL = 'https://api.spoonacular.com/recipes';

/**
 * Spoonacular Service
 * Proxies requests to Spoonacular API and formats them for the Flutter app.
 */

async function searchRecipes({ query, cuisine, diet, type, includeIngredients, number = 10 }) {
    if (!API_KEY) throw new Error('SPOONACULAR_API_KEY is missing');

    try {
        const response = await axios.get(`${BASE_URL}/complexSearch`, {
            params: {
                apiKey: API_KEY,
                query,
                cuisine,
                diet,
                type,
                includeIngredients,
                number,
                addRecipeInformation: true,
                fillIngredients: true
            }
        });

        return response.data;
    } catch (error) {
        console.error('Spoonacular search failed:', error.response?.data || error.message);
        throw new Error('Failed to search recipes from Spoonacular');
    }
}

async function getRecipeDetails(recipeId) {
    if (!API_KEY) throw new Error('SPOONACULAR_API_KEY is missing');

    try {
        const response = await axios.get(`${BASE_URL}/${recipeId}/information`, {
            params: {
                apiKey: API_KEY
            }
        });

        return response.data;
    } catch (error) {
        console.error('Spoonacular details failed:', error.response?.data || error.message);
        throw new Error('Failed to fetch recipe details from Spoonacular');
    }
}

module.exports = {
    searchRecipes,
    getRecipeDetails
};

import axios from "axios";

const BASE_URL = "https://api.spoonacular.com/recipes";

export interface SearchFilters {
  query: string;
  cuisine?: string;
  diet?: string;
  type?: string;
  includeIngredients?: string;
}

export const searchRecipes = async (filters: SearchFilters) => {
  const params: any = {
    apiKey: process.env.SPOONACULAR_API_KEY,
    query: filters.query,
    number: 10,
    addRecipeInformation: true,
  };

  if (filters.cuisine) params.cuisine = filters.cuisine;
  if (filters.diet) params.diet = filters.diet;
  if (filters.type) params.type = filters.type;
  if (filters.includeIngredients) params.includeIngredients = filters.includeIngredients;

  if (filters.includeIngredients) params.includeIngredients = filters.includeIngredients;

  if (filters.includeIngredients) params.includeIngredients = filters.includeIngredients;

  const apiKey = process.env.SPOONACULAR_API_KEY;
  if (!apiKey) {
    console.error("CRITICAL: SPOONACULAR_API_KEY is not defined in environment variables!");
    throw new Error("Spoonacular API key is missing");
  }

  // Log first 4 chars of key for debugging
  const keyPreview = apiKey.substring(0, 4) + "****";
  console.log("Calling Spoonacular Search with key:", keyPreview, "params:", JSON.stringify({ ...params, apiKey: 'HIDDEN' }));

  try {
    const response = await axios.get(`${BASE_URL}/complexSearch`, { params });
    console.log("Spoonacular response status:", response.status);
    console.log("Spoonacular results count:", response.data.results?.length);
    return response.data;
  } catch (error: any) {
    if (axios.isAxiosError(error)) {
      console.error("Spoonacular API Error:", error.response?.status, error.response?.data);
    } else {
      console.error("Spoonacular Error:", error);
    }
    throw error;
  }
};

export const getRecipeById = async (id: number) => {
  const apiKey = process.env.SPOONACULAR_API_KEY;
  if (!apiKey) {
    console.error("CRITICAL: SPOONACULAR_API_KEY is missing for getRecipeById");
    throw new Error("Spoonacular API key is missing");
  }

  try {
    const response = await axios.get(`${BASE_URL}/${id}/information`, {
      params: {
        apiKey: apiKey,
        includeNutrition: true,
      },
    });

    // Logging for debugging missing fields
    console.log(`Spoonacular Details for ID ${id}:`);
    console.log("- extendedIngredients count:", response.data.extendedIngredients?.length);
    console.log("- analyzedInstructions count:", response.data.analyzedInstructions?.length);
    console.log("- nutrition found:", !!response.data.nutrition);

    return response.data;
  } catch (error: any) {
    console.error(`Error fetching recipe ${id}:`, error.message);
    throw error;
  }
};

const supabase = require('./supabase');

/**
 * Favorite Service - Supabase Implementation
 * Manages user's favorite recipes and likes with real database persistence.
 */

/**
 * Get all favorites for a user
 */
const getFavorites = async (userId) => {
    if (!userId) return [];

    const { data: favorites, error } = await supabase
        .from('favorites')
        .select('recipe_data')
        .eq('user_id', userId);

    if (error) {
        console.error('Supabase favorites fetch error:', error);
        return [];
    }

    return favorites.map(f => f.recipe_data);
};

/**
 * Add a recipe to user's favorites
 */
const addFavorite = async (userId, recipe) => {
    if (!userId || !recipe) return [];

    // Check if already favorite to avoid duplicates
    const { data: existing } = await supabase
        .from('favorites')
        .select('id')
        .eq('user_id', userId)
        .eq('recipe_id', recipe.id)
        .single();

    if (existing) {
        return getFavorites(userId);
    }

    const { error } = await supabase
        .from('favorites')
        .insert([{
            user_id: userId,
            recipe_id: recipe.id,
            recipe_data: {
                ...recipe,
                favoritedAt: new Date().toISOString()
            }
        }]);

    if (error) {
        console.error('Supabase favorite addition error:', error);
        throw new Error('Failed to add favorite');
    }

    return getFavorites(userId);
};

/**
 * Remove a recipe from user's favorites
 */
const removeFavorite = async (userId, recipeId) => {
    if (!userId || !recipeId) return [];

    const { error } = await supabase
        .from('favorites')
        .delete()
        .eq('user_id', userId)
        .eq('recipe_id', recipeId);

    if (error) {
        console.error('Supabase favorite removal error:', error);
        throw new Error('Failed to remove favorite');
    }

    return getFavorites(userId);
};

module.exports = {
    getFavorites,
    addFavorite,
    removeFavorite
};

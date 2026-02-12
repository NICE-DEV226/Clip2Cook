import prisma from '../utils/prisma';
import { AppError } from '../utils/AppError';
import { Prisma } from '@prisma/client';

export const createRecipeFromVideo = async (userId: string, videoId: string) => {
    const video = await prisma.video.findUnique({
        where: { id: videoId },
    });

    if (!video) throw new AppError('Video not found', 404);
    if (video.userId !== userId) throw new AppError('Not authorized', 403);
    if (video.status !== 'COMPLETED' || !video.analysisResult) {
        throw new AppError('Video analysis not ready yet', 400);
    }

    // Check if recipe already exists for this video
    const existing = await prisma.recipe.findUnique({
        where: { videoId },
    });
    if (existing) return existing;

    const analysis = video.analysisResult as any;

    // Map analysis result to Recipe
    const recipe = await prisma.recipe.create({
        data: {
            userId,
            videoId,
            title: analysis.dishName || 'Untitled Recipe',
            ingredients: analysis.detectedIngredients || [],
            steps: analysis.cookingSteps || [], // Assuming mock returns this
            isFavorite: false,
        },
    });

    return recipe;
};

export const getAllRecipes = async (userId: string) => {
    return await prisma.recipe.findMany({
        where: { userId },
        orderBy: { createdAt: 'desc' },
    });
};

export const getRecipe = async (recipeId: string, userId: string) => {
    const recipe = await prisma.recipe.findFirst({
        where: { id: recipeId, userId },
    });
    if (!recipe) throw new AppError('Recipe not found', 404);
    return recipe;
};

export const toggleFavorite = async (recipeId: string, userId: string) => {
    const recipe = await getRecipe(recipeId, userId);

    return await prisma.recipe.update({
        where: { id: recipeId },
        data: { isFavorite: !recipe.isFavorite },
    });
};

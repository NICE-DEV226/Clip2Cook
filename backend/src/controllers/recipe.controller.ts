import { Request, Response, NextFunction } from 'express';
import * as recipeService from '../services/recipe.service';
import { sendResponse } from '../utils/response';
import { AppError } from '../utils/AppError';

export const generateFromVideo = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const { videoId } = req.body;
        if (!videoId) return next(new AppError('Video ID is required', 400));

        const recipe = await recipeService.createRecipeFromVideo(req.user.id, videoId);
        sendResponse(res, 201, 'Recipe generated', { recipe });
    } catch (error) {
        next(error);
    }
};

export const getAll = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const recipes = await recipeService.getAllRecipes(req.user.id);
        sendResponse(res, 200, 'All recipes', { recipes });
    } catch (error) {
        next(error);
    }
};

export const getOne = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const recipe = await recipeService.getRecipe(req.params.id, req.user.id);
        sendResponse(res, 200, 'Recipe details', { recipe });
    } catch (error) {
        next(error);
    }
};

export const toggleFav = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const recipe = await recipeService.toggleFavorite(req.params.id, req.user.id);
        sendResponse(res, 200, 'Favorite toggled', { recipe });
    } catch (error) {
        next(error);
    }
};

import { Request, Response, NextFunction } from 'express';
import * as userService from '../services/user.service';
import { sendResponse } from '../utils/response';
import { AppError } from '../utils/AppError';

export const getMe = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const user = await userService.getProfile(req.user.id);
        sendResponse(res, 200, 'User profile', { user });
    } catch (error) {
        next(error);
    }
};

export const updateMe = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const updatedUser = await userService.updateProfile(req.user.id, req.body);
        sendResponse(res, 200, 'Profile updated', { user: updatedUser });
    } catch (error) {
        next(error);
    }
};

export const deleteMe = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        await userService.deleteProfile(req.user.id);
        sendResponse(res, 204, 'Profile deleted');
    } catch (error) {
        next(error);
    }
};

export const uploadAvatar = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));

        if (!req.file) {
            return next(new AppError('No file uploaded', 400));
        }

        // Generate avatar URL (relative path)
        const avatarUrl = `/uploads/avatars/${req.file.filename}`;

        // Update user's avatar in database
        const updatedUser = await userService.updateAvatar(req.user.id, avatarUrl);

        sendResponse(res, 200, 'Avatar uploaded successfully', {
            user: updatedUser,
            avatarUrl
        });
    } catch (error) {
        next(error);
    }
};
export const updateSubscription = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));

        const { is_premium, subscription_expire_at } = req.body;

        // Basic validation could be improved
        const expiresAt = subscription_expire_at ? new Date(subscription_expire_at) : null;

        const updatedUser = await userService.updateSubscription(req.user.id, is_premium, expiresAt);

        sendResponse(res, 200, 'Subscription updated', { user: updatedUser });
    } catch (error) {
        next(error);
    }
};

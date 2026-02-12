import { Request, Response, NextFunction } from 'express';
import * as subService from '../services/subscription.service';
import { sendResponse } from '../utils/response';
import { AppError } from '../utils/AppError';

export const getMe = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const subscription = await subService.getSubscription(req.user.id);
        sendResponse(res, 200, 'Current subscription', { subscription });
    } catch (error) {
        next(error);
    }
};

export const upgrade = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const subscription = await subService.upgradeSubscription(req.user.id);
        sendResponse(res, 200, 'Subscription upgraded to Premium', { subscription });
    } catch (error) {
        next(error);
    }
};

export const cancel = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const subscription = await subService.cancelSubscription(req.user.id);
        sendResponse(res, 200, 'Subscription canceled', { subscription });
    } catch (error) {
        next(error);
    }
};

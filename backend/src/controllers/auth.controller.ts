import { Request, Response, NextFunction } from 'express';
import authService from '../services/auth.service';
import { sendResponse } from '../utils/response';

export const register = async (
    req: Request,
    res: Response,
    next: NextFunction
) => {
    try {
        const result = await authService.register(req.body);
        sendResponse(res, 201, 'User registered successfully', result);
    } catch (error) {
        next(error);
    }
};

export const login = async (
    req: Request,
    res: Response,
    next: NextFunction
) => {
    try {
        const result = await authService.login(req.body);
        sendResponse(res, 200, 'Logged in successfully', result);
    } catch (error) {
        next(error);
    }
};

export const getMe = (req: Request, res: Response, next: NextFunction) => {
    // User is already attached to req by protect middleware
    const user = req.user;
    // Ensure password is not sent back (though it should be handled by service usually, here we just return the user obj attached to req which comes from DB)
    // Ideally, use a transformation or just rely on the fact that we might want to sanitize it again.
    // Using a helper to remove sensitive fields is good practice.
    if (user) {
        const { password, ...safeUser } = user as any; // Cast to bypass strict type check for now if needed, or better, type it properly
        sendResponse(res, 200, 'Current user profile', { user: safeUser });
    } else {
        // Should not happen if protected
        sendResponse(res, 401, 'Not authenticated');
    }
};

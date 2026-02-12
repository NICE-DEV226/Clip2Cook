import { Request, Response, NextFunction } from 'express';
import * as listService from '../services/shoppingList.service';
import { sendResponse } from '../utils/response';
import { AppError } from '../utils/AppError';

export const create = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const list = await listService.createList(req.user.id, req.body.items);
        sendResponse(res, 201, 'Shopping list created', { list });
    } catch (error) {
        next(error);
    }
};

export const get = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const list = await listService.getList(req.params.id, req.user.id);
        sendResponse(res, 200, 'Shopping list details', { list });
    } catch (error) {
        next(error);
    }
};

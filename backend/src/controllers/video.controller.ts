import { Request, Response, NextFunction } from 'express';
import * as videoService from '../services/video.service';
import { sendResponse } from '../utils/response';
import { AppError } from '../utils/AppError';

export const analyzeVideo = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const result = await videoService.createVideoAnalysis(req.user.id, req.body.videoUrl);
        sendResponse(res, 201, 'Video analysis started', { video: result });
    } catch (error) {
        next(error);
    }
};

export const getStatus = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const video = await videoService.getVideoStatus(req.params.id, req.user.id);
        sendResponse(res, 200, 'Video status', { video });
    } catch (error) {
        next(error);
    }
};

export const getHistory = async (req: Request, res: Response, next: NextFunction) => {
    try {
        if (!req.user) return next(new AppError('Not authenticated', 401));
        const videos = await videoService.getUserHistory(req.user.id);
        sendResponse(res, 200, 'Analysis history', { videos });
    } catch (error) {
        next(error);
    }
};

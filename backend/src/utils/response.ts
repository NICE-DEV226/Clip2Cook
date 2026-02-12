import { Response } from 'express';

export const sendResponse = <T>(
    res: Response,
    statusCode: number,
    message: string,
    data?: T
) => {
    res.status(statusCode).json({
        status: `${statusCode}`.startsWith('4') ? 'fail' : 'success',
        message,
        data,
    });
};

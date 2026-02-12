import express, { Application, Request, Response, NextFunction } from 'express';
import helmet from 'helmet';
import cors from 'cors';
import morgan from 'morgan';
import { globalErrorHandler } from './middlewares/errorHandler';
import { AppError } from './utils/AppError';
import logger from './utils/logger';

// Start Import Routes
import authRoutes from './routes/auth.routes';
import userRoutes from './routes/user.routes';
import videoRoutes from './routes/video.routes';
import recipeRoutes from './routes/recipe.routes';
import shoppingListRoutes from './routes/shoppingList.routes';
import subscriptionRoutes from './routes/subscription.routes';



const app: Application = express();

// 1) GLOBAL MIDDLEWARES
// Set security HTTP headers
app.use(helmet());

// Implement CORS
app.use(cors());
app.options('*', cors());

// Development logging
if (process.env.NODE_ENV === 'development') {
    app.use(morgan('dev'));
}

// Body parser, reading data from body into req.body
app.use(express.json({ limit: '10kb' }));
app.use(express.urlencoded({ extended: true, limit: '10kb' }));

// Serve static files from uploads directory
app.use('/uploads', express.static('uploads'));

// Test middleware
app.use((req: Request, res: Response, next: NextFunction) => {
    logger.info(`Request received: ${req.method} ${req.url}`);
    next();
});

// 2) ROUTES
app.get('/', (req: Request, res: Response) => {
    res.status(200).json({
        message: 'Welcome to Clip2Cook API',
        version: '1.0.0'
    });
});

app.use('/api/v1/auth', authRoutes);
app.use('/api/v1/users', userRoutes);
app.use('/api/v1/videos', videoRoutes);
app.use('/api/v1/recipes', recipeRoutes);
app.use('/api/v1/shopping-lists', shoppingListRoutes);
app.use('/api/v1/subscriptions', subscriptionRoutes);


// 3) UNHANDLED ROUTES
app.all('*', (req: Request, res: Response, next: NextFunction) => {
    next(new AppError(`Can't find ${req.originalUrl} on this server!`, 404));
});

// 4) GLOBAL ERROR HANDLER
app.use(globalErrorHandler);

export default app;

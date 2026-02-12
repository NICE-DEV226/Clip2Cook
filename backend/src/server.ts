import dotenv from 'dotenv';
import logger from './utils/logger';

// Handle uncaught exceptions
process.on('uncaughtException', (err: any) => {
    logger.error('UNCAUGHT EXCEPTION! 💥 Shutting down...');
    logger.error(err);
    process.exit(1);
});

import path from 'path';

dotenv.config();

// Fallback: If API key is missing, try loading from parent directory (project root)
if (!process.env.SPOONACULAR_API_KEY) {
    const rootEnvPath = path.resolve(process.cwd(), '..', '.env');
    console.log("SPOONACULAR_API_KEY not found in backend/.env, attempting to load from:", rootEnvPath);
    dotenv.config({ path: rootEnvPath });
}

import app from './app';

const port = process.env.PORT || 3000;

const server = app.listen(port, () => {
    logger.info(`App running on port ${port}...`);
});

// Handle unhandled rejections
process.on('unhandledRejection', (err: any) => {
    logger.error('UNHANDLED REJECTION! 💥 Shutting down...');
    logger.error(err);
    server.close(() => {
        process.exit(1);
    });
});

// Handle SIGTERM
process.on('SIGTERM', () => {
    logger.info('👋 SIGTERM RECEIVED. Shutting down gracefully');
    server.close(() => {
        logger.info('💥 Process terminated!');
    });
});

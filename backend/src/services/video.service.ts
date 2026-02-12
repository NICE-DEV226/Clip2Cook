import prisma from '../utils/prisma';
import { AppError } from '../utils/AppError';
import { VideoStatus } from '@prisma/client';

export const createVideoAnalysis = async (userId: string, videoUrl: string) => {
    // Check quotas here (mocked for now, but good to place hook)
    const user = await prisma.user.findUnique({ where: { id: userId } });
    if (user && user.quotaUsed >= 5 && user.subscriptionTier === 'FREE') {
        throw new AppError('Free quota exceeded. Please upgrade.', 403);
    }

    const video = await prisma.video.create({
        data: {
            userId,
            originalUrl: videoUrl,
            status: 'PENDING',
        },
    });

    // Mock Async Processing: 
    // In a real app, this would push to a queue (Bull/RabbitMQ).
    // Here we just simulate it by updating it after a distinct timeout (not recommended IN response, but fine for MVP demo without actual worker).
    // Actually, to simulate polling, we leave it as PENDING.
    // The 'startProcessing' mock can be called or assumed to be background.
    // We'll return it immediately.

    // Simulate background processing start
    setTimeout(async () => {
        try {
            await prisma.video.update({
                where: { id: video.id },
                data: { status: 'PROCESSING' },
            });

            // Simulate completion after 5 seconds
            setTimeout(async () => {
                await prisma.video.update({
                    where: { id: video.id },
                    data: {
                        status: 'COMPLETED',
                        analysisResult: {
                            dishName: "Panda's Secret Bamboo Stir Fry",
                            confidence: 0.98,
                            detectedIngredients: ["Bamboo Shoots", "Soy Sauce", "Ginger", "Garlic"],
                            cookingMethod: "Stir Fry"
                        }
                    },
                });

                // Update user quota
                await prisma.user.update({
                    where: { id: userId },
                    data: { quotaUsed: { increment: 1 } }
                });

            }, 5000);
        } catch (e) {
            console.error("Mock processing failed", e);
        }
    }, 1000);

    return video;
};

export const getVideoStatus = async (videoId: string, userId: string) => {
    const video = await prisma.video.findFirst({
        where: { id: videoId, userId },
    });

    if (!video) throw new AppError('Video not found', 404);

    // Add a helper for progress calculation based on time if status is PROCESSING?
    // For now, status is enough.
    return video;
};

export const getUserHistory = async (userId: string) => {
    const videos = await prisma.video.findMany({
        where: { userId },
        orderBy: { createdAt: 'desc' },
    });
    return videos;
};

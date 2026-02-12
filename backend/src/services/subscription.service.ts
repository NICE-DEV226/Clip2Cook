import prisma from '../utils/prisma';
import { AppError } from '../utils/AppError';
import { SubscriptionTier } from '@prisma/client';

export const getSubscription = async (userId: string) => {
    let sub = await prisma.subscription.findUnique({
        where: { userId },
    });

    // If no subscription record, assume FREE default behavior or create one
    if (!sub) {
        // Optionally create a default free sub record?
        // For now just return null or a mock object
        return { tier: 'FREE', status: 'active' };
    }
    return sub;
};

export const upgradeSubscription = async (userId: string) => {
    // Mock payment processing
    // In real app, integrate Stripe here.

    const sub = await prisma.subscription.upsert({
        where: { userId },
        update: {
            tier: 'PREMIUM',
            status: 'active',
            startDate: new Date(),
            endDate: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000), // 30 days
        },
        create: {
            userId,
            tier: 'PREMIUM',
            status: 'active',
            endDate: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
        },
    });

    // Also update User field for quick access
    await prisma.user.update({
        where: { id: userId },
        data: { subscriptionTier: 'PREMIUM' },
    });

    return sub;
};

export const cancelSubscription = async (userId: string) => {
    const sub = await prisma.subscription.update({
        where: { userId },
        data: {
            status: 'canceled',
            // We might keep the tier until endDate in a real app
            tier: 'FREE',
        },
    });

    await prisma.user.update({
        where: { id: userId },
        data: { subscriptionTier: 'FREE' },
    });

    return sub;
};

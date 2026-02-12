import prisma from '../utils/prisma';
import { AppError } from '../utils/AppError';

export const getProfile = async (userId: string) => {
    const user = await prisma.user.findUnique({
        where: { id: userId },
        select: {
            id: true,
            email: true,
            name: true,
            role: true,
            subscriptionTier: true,
            quotaUsed: true,
            avatarUrl: true,
            createdAt: true,
        },
    });

    if (!user) throw new AppError('User not found', 404);
    return user;
};

export const updateProfile = async (userId: string, data: any) => {
    const user = await prisma.user.update({
        where: { id: userId },
        data: {
            name: data.name,
            email: data.email, // If email changes, might need re-verification logic in real app
        },
        select: {
            id: true,
            email: true,
            name: true,
            role: true,
            avatarUrl: true,
        },
    });

    return user;
};

export const deleteProfile = async (userId: string) => {
    await prisma.user.delete({
        where: { id: userId },
    });
    return null;
};

export const updateAvatar = async (userId: string, avatarUrl: string) => {
    const user = await prisma.user.update({
        where: { id: userId },
        data: { avatarUrl },
        select: {
            id: true,
            email: true,
            name: true,
            role: true,
            avatarUrl: true,
        },
    });
    return user;
};

export const updateSubscription = async (userId: string, isPremium: boolean, expiresAt: Date | null) => {
    const user = await prisma.user.update({
        where: { id: userId },
        data: {
            isPremium: isPremium,
            subscriptionExpireAt: expiresAt
        },
        select: {
            id: true,
            email: true,
            isPremium: true,
            subscriptionExpireAt: true,
        },
    });
    return user;
};

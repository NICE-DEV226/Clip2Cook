import prisma from '../utils/prisma';
import { AppError } from '../utils/AppError';

export const createList = async (userId: string, items: string[]) => {
    return await prisma.shoppingList.create({
        data: {
            userId,
            items: items, // Prisma supports String[] for Json too if mapping correctly or just passed as array
        },
    });
};

export const getList = async (listId: string, userId: string) => {
    const list = await prisma.shoppingList.findFirst({
        where: { id: listId, userId },
    });
    if (!list) throw new AppError('Shopping list not found', 404);
    return list;
};

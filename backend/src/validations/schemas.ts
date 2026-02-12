import { z } from 'zod';

export const registerSchema = z.object({
    body: z.object({
        email: z.string().email(),
        password: z.string().min(6),
        name: z.string().optional(),
    }),
});

export const loginSchema = z.object({
    body: z.object({
        email: z.string().email(),
        password: z.string(),
    }),
});

export const updateProfileSchema = z.object({
    body: z.object({
        name: z.string().optional(),
        email: z.string().email().optional(),
    }),
});

export const createVideoSchema = z.object({
    body: z.object({
        videoUrl: z.string().url(),
    }),
});

export const createShoppingListSchema = z.object({
    body: z.object({
        items: z.array(z.string()).min(1),
    }),
});

const fs = require('fs').promises;
const path = require('path');
const supabase = require('./supabase');
const eventService = require('./event.service');

const CACHE_DIR = path.join(__dirname, '../../data/cache');

/**
 * Admin Service - Supabase Implementation
 * Provides orchestration utility for the entire platform using real DB queries.
 */

/**
 * List all user profiles from Supabase
 */
const getAllUsers = async () => {
    try {
        const { data: profiles, error } = await supabase
            .from('profiles')
            .select('*')
            .order('created_at', { ascending: false });

        if (error) {
            console.error('Supabase admin fetch users error:', error);
            return [];
        }

        return profiles.map(p => ({
            userId: p.id,
            tier: p.tier,
            usage: p.usage,
            createdAt: p.created_at,
            updatedAt: p.updated_at,
            lastUsedAt: p.last_used_at
        }));
    } catch (error) {
        return [];
    }
};

/**
 * Update user tier in Supabase
 */
const updateUserTier = async (userId, tier) => {
    try {
        const { data: updated, error } = await supabase
            .from('profiles')
            .update({
                tier,
                updated_at: new Date().toISOString()
            })
            .eq('id', userId)
            .select()
            .single();

        if (error) {
            console.error('Supabase admin update tier error:', error);
            return null;
        }

        await eventService.logEvent('TIER_UPGRADED_BY_ADMIN', userId, { to: tier });
        return updated;
    } catch (error) {
        return null;
    }
};

/**
 * Reset usage count for a user in Supabase
 */
const resetUserUsage = async (userId) => {
    try {
        const { data: updated, error } = await supabase
            .from('profiles')
            .update({
                usage: 0,
                updated_at: new Date().toISOString()
            })
            .eq('id', userId)
            .select()
            .single();

        if (error) {
            console.error('Supabase admin reset usage error:', error);
            return null;
        }

        await eventService.logEvent('USAGE_RESET_BY_ADMIN', userId);
        return updated;
    } catch (error) {
        return null;
    }
};

/**
 * Get Cache statistics (Disk usage & count)
 * This remains local as it monitors the VPS file system.
 */
const getCacheStats = async () => {
    try {
        await fs.mkdir(CACHE_DIR, { recursive: true });
        const files = await fs.readdir(CACHE_DIR);
        const jsonFiles = files.filter(f => f.endsWith('.json'));

        let totalSize = 0;
        for (const file of jsonFiles) {
            try {
                const stats = await fs.stat(path.join(CACHE_DIR, file));
                totalSize += stats.size;
            } catch (e) { }
        }

        let systemDiskUsage = 0;
        try {
            const stats = await fs.statfs(CACHE_DIR);
            const total = stats.blocks * stats.bsize;
            const available = stats.bavail * stats.bsize;
            const used = total - available;
            systemDiskUsage = Math.round((used / total) * 100);
        } catch (e) {
            systemDiskUsage = 15; // Mock for platforms where statfs fails
        }

        return {
            itemCount: jsonFiles.length,
            totalSizeBytes: totalSize,
            totalSizeMB: (totalSize / (1024 * 1024)).toFixed(2),
            systemDiskUsage
        };
    } catch (error) {
        return { itemCount: 0, totalSizeBytes: 0, totalSizeMB: 0, systemDiskUsage: 0 };
    }
};

/**
 * Wipe the entire cache
 */
const clearCache = async () => {
    try {
        const files = await fs.readdir(CACHE_DIR);
        for (const file of files) {
            await fs.unlink(path.join(CACHE_DIR, file)).catch(() => { });
        }
        return { success: true, filesDeleted: files.length };
    } catch (error) {
        throw new Error('Failed to clear cache');
    }
};

/**
 * Get system events log from Supabase
 */
const getRecentEvents = async (limit) => {
    return await eventService.getRecentEvents(limit);
};

/**
 * Get detailed information for a single user from Supabase
 */
const getUserDetails = async (userId) => {
    try {
        const { data: profile, error } = await supabase
            .from('profiles')
            .select('*')
            .eq('id', userId)
            .single();

        if (error) return null;

        return {
            userId: profile.id,
            tier: profile.tier,
            usage: profile.usage,
            createdAt: profile.created_at,
            updatedAt: profile.updated_at,
            lastUsedAt: profile.last_used_at
        };
    } catch (error) {
        return null;
    }
};

module.exports = {
    getAllUsers,
    updateUserTier,
    resetUserUsage,
    getCacheStats,
    clearCache,
    getRecentEvents,
    getUserDetails
};

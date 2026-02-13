const supabase = require('./supabase');
const eventService = require('./event.service');
const configService = require('./config.service');

/**
 * User Service - Supabase Implementation
 * Manages user quotas and tiers using real database persistence.
 */

const Tiers = {
    FREE: 'FREE',
    PRO: 'PRO'
};

const DEFAULT_LIMITS = {
    FREE: 3,
    PRO: 1000
};

/**
 * Get or create a user profile in Supabase
 */
const getOrCreateUser = async (userId) => {
    if (!userId) return null;

    // Try to get user from Supabase
    const { data: profile, error } = await supabase
        .from('profiles')
        .select('*')
        .eq('id', userId)
        .single();

    if (error && error.code !== 'PGRST116') { // PGRST116 is "not found"
        console.error('Supabase profile fetch error:', error);
        throw new Error('Failed to fetch user profile');
    }

    if (profile) {
        return {
            userId: profile.id,
            tier: profile.tier || Tiers.FREE,
            usage: profile.usage || 0,
            createdAt: profile.created_at,
            lastUsedAt: profile.last_used_at
        };
    }

    // Create new profile if not found
    const newProfile = {
        id: userId,
        tier: Tiers.FREE,
        usage: 0,
        created_at: new Date().toISOString()
    };

    const { data: created, error: createError } = await supabase
        .from('profiles')
        .insert([newProfile])
        .select()
        .single();

    if (createError) {
        console.error('Supabase profile creation error:', createError);
        throw new Error('Failed to create user profile');
    }

    await eventService.logEvent('NEW_USER', userId, { tier: Tiers.FREE });

    return {
        userId: created.id,
        tier: created.tier,
        usage: created.usage,
        createdAt: created.created_at
    };
};

/**
 * Check if a user can process a video
 */
const canProcess = async (userId) => {
    if (!userId) return { allowed: false, error: 'MISSING_USER_ID' };

    const user = await getOrCreateUser(userId);
    const config = await configService.getConfig();

    const limit = user.tier === Tiers.PRO ? DEFAULT_LIMITS.PRO : config.freeAnalysisLimit;

    if (user.usage >= limit) {
        await eventService.logEvent('QUOTA_REACHED', userId, { usage: user.usage, limit: limit, tier: user.tier });
        return {
            allowed: false,
            tier: user.tier,
            usage: user.usage,
            limit: limit,
            error: 'QUOTA_EXCEEDED'
        };
    }

    return { allowed: true, currentUsage: user.usage, limit: limit, tier: user.tier };
};

/**
 * Increment usage in Supabase
 */
const trackUsage = async (userId) => {
    if (!userId) return null;

    const { data, error } = await supabase.rpc('increment_usage', { user_id: userId });

    if (error) {
        // Fallback if RPC doesn't exist (though RPC is preferred for atomic updates)
        const user = await getOrCreateUser(userId);
        const { data: updated, error: updateError } = await supabase
            .from('profiles')
            .update({
                usage: (user.usage || 0) + 1,
                last_used_at: new Date().toISOString()
            })
            .eq('id', userId)
            .select()
            .single();

        if (updateError) {
            console.error('Failed to track usage:', updateError);
            return null;
        }
        return updated;
    }

    return data;
};

/**
 * Set user tier (Uprade to PRO)
 */
const setUserTier = async (userId, tier) => {
    if (!userId || !Tiers[tier]) return null;

    const { data, error } = await supabase
        .from('profiles')
        .update({ tier, updated_at: new Date().toISOString() })
        .eq('id', userId)
        .select()
        .single();

    if (error) {
        console.error('Failed to set user tier:', error);
        return null;
    }

    await eventService.logEvent('TIER_UPGRADED', userId, { to: tier });
    return data;
};

/**
 * Get detailed quota information for Flutter UI
 */
const getQuotaInfo = async (userId) => {
    const user = await getOrCreateUser(userId);
    const config = await configService.getConfig();

    const limit = user.tier === Tiers.PRO ? DEFAULT_LIMITS.PRO : config.freeAnalysisLimit;
    const remaining = Math.max(0, limit - user.usage);

    const resetDate = new Date();
    resetDate.setMonth(resetDate.getMonth() + 1);
    resetDate.setDate(1);
    resetDate.setHours(0, 0, 0, 0);

    return {
        used: user.usage,
        limit: limit,
        remaining: remaining,
        resetDate: resetDate.toISOString(),
        tier: user.tier,
        nextTier: user.tier === Tiers.FREE ? {
            name: Tiers.PRO,
            limit: DEFAULT_LIMITS.PRO,
            benefits: ['Unlimited analyses', 'Priority processing', 'Advanced features']
        } : null
    };
};

/**
 * Get user analytics for Flutter dashboard
 */
const getUserAnalytics = async (userId) => {
    const user = await getOrCreateUser(userId);

    return {
        totalAnalyses: user.usage,
        memberSince: user.createdAt,
        lastActivity: user.lastUsedAt || user.createdAt,
        tier: user.tier,
        favoriteLanguage: 'fr', // In production, calculate from analyzed recipes
        avgProcessingTime: '45s',
        successRate: '94%'
    };
};

module.exports = {
    canProcess,
    trackUsage,
    setUserTier,
    getQuotaInfo,
    getUserAnalytics,
    getOrCreateUser,
    Tiers
};

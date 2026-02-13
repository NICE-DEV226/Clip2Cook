const supabase = require('./supabase');

/**
 * Event Service - Supabase Implementation
 * Handles historical logging of platform business events for BI and Admin.
 */

/**
 * Log a new event to Supabase
 * @param {string} type - Event type (e.g. 'QUOTA_REACHED', 'NEW_USER')
 * @param {string} userId - Target user ID (uuid)
 * @param {object} metadata - Additional context
 */
const logEvent = async (type, userId, metadata = {}) => {
    try {
        const { data, error } = await supabase
            .from('events')
            .insert([{
                type,
                user_id: userId,
                metadata,
                timestamp: new Date().toISOString()
            }]);

        if (error) {
            console.error('Supabase event log error:', error);
            return null;
        }

        return data;
    } catch (error) {
        console.error('Failed to log event:', error);
        return null;
    }
};

/**
 * Get recent events from Supabase
 * @param {number} limit - Number of events to return
 */
const getRecentEvents = async (limit = 50) => {
    try {
        const { data, error } = await supabase
            .from('events')
            .select('*')
            .order('timestamp', { ascending: false })
            .limit(limit);

        if (error) {
            console.error('Supabase events fetch error:', error);
            return [];
        }

        return data.map(event => ({
            id: event.id,
            type: event.type,
            userId: event.user_id,
            metadata: event.metadata,
            timestamp: event.timestamp
        }));
    } catch (error) {
        console.error('Failed to fetch events:', error);
        return [];
    }
};

module.exports = {
    logEvent,
    getRecentEvents
};

const adminService = require('../services/admin.service');
const announcementService = require('../services/announcement.service');

const getUsers = async (request, reply) => {
    const users = await adminService.getAllUsers();
    return { success: true, count: users.length, users };
};

const updateUserTier = async (request, reply) => {
    const { userId, tier } = request.body;
    if (!userId || !tier) {
        return reply.status(400).send({ success: false, message: 'userId and tier are required' });
    }

    const user = await adminService.updateUserTier(userId, tier);
    if (!user) {
        return reply.status(404).send({ success: false, message: 'User not found' });
    }

    return { success: true, message: `User ${userId} updated to ${tier}`, user };
};

const resetUsage = async (request, reply) => {
    const { userId } = request.body;
    if (!userId) {
        return reply.status(400).send({ success: false, message: 'userId is required' });
    }

    const user = await adminService.resetUserUsage(userId);
    if (!user) {
        return reply.status(404).send({ success: false, message: 'User not found' });
    }

    return { success: true, message: `Usage for ${userId} reset to 0`, user };
};

const getCacheStats = async (request, reply) => {
    const stats = await adminService.getCacheStats();
    return { success: true, stats };
};

const clearCache = async (request, reply) => {
    const result = await adminService.clearCache();
    return { success: true, message: 'Cache cleared successfully', result };
};

const updateAnnouncement = async (request, reply) => {
    const { message } = request.body;
    const result = await announcementService.setAnnouncement(message);
    return { success: true, message: 'Announcement updated', result };
};

const getEvents = async (request, reply) => {
    const limit = parseInt(request.query.limit) || 50;
    const events = await adminService.getRecentEvents(limit);
    return { success: true, events };
};

const getUserDetails = async (request, reply) => {
    const { userId } = request.params;
    const user = await adminService.getUserDetails(userId);
    if (!user) {
        return reply.status(404).send({ success: false, error: 'User not found' });
    }
    return { success: true, user };
};

module.exports = {
    getUsers,
    updateUserTier,
    resetUsage,
    getCacheStats,
    clearCache,
    updateAnnouncement,
    getEvents,
    getUserDetails
};

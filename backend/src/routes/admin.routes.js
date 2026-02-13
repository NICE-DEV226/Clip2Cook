const adminController = require('../controllers/admin.controller');

async function adminRoutes(fastify, options) {
    // GET /api/v1/admin/users
    fastify.get('/users', adminController.getUsers);

    // POST /api/v1/admin/users/tier
    fastify.post('/users/tier', adminController.updateUserTier);

    // POST /api/v1/admin/users/reset
    fastify.post('/users/reset', adminController.resetUsage);

    // GET /api/v1/admin/cache
    fastify.get('/cache', adminController.getCacheStats);

    // POST /api/v1/admin/cache/clear
    fastify.post('/cache/clear', adminController.clearCache);

    // POST /api/v1/admin/announcement
    fastify.post('/announcement', adminController.updateAnnouncement);

    // GLOBAL CONFIG [NEW]
    fastify.get('/config', async (request, reply) => {
        const configService = require('../services/config.service');
        return { success: true, config: await configService.getConfig() };
    });

    fastify.post('/config', async (request, reply) => {
        const configService = require('../services/config.service');
        const config = await configService.updateConfig(request.body);
        return { success: true, config };
    });

    // Live Activity & Intelligence [NEW]
    fastify.get('/events', adminController.getEvents);
    fastify.get('/users/:userId', adminController.getUserDetails);
}

module.exports = adminRoutes;

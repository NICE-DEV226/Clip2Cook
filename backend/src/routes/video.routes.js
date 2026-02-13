const videoController = require('../controllers/video.controller');

async function videoRoutes(fastify, options) {
  // POST /api/v1/analyze-video (Flutter-compatible)
  fastify.post('/analyze-video', {
    schema: {
      body: {
        type: 'object',
        required: ['video_url', 'language'],
        properties: {
          video_url: { type: 'string' },
          language: { type: 'string', enum: ['fr', 'en'] },
          userId: { type: 'string' },
          deviceInfo: {
            type: 'object',
            properties: {
              platform: { type: 'string', enum: ['android', 'ios'] },
              appVersion: { type: 'string' },
              deviceModel: { type: 'string' }
            }
          }
        }
      }
    }
  }, videoController.analyzeVideo);

  // POST /api/v1/upload (Video upload + Auto-analyze)
  fastify.post('/upload', {
    schema: {
      querystring: {
        type: 'object',
        properties: {
          language: { type: 'string', enum: ['fr', 'en'], default: 'en' }
        }
      }
    }
  }, videoController.uploadAndAnalyze);

  // GET /api/v1/user/quota (Flutter quota check)
  fastify.get('/user/quota', {
    preHandler: async (request, reply) => {
      const userId = request.headers['x-user-id'];
      if (!userId) {
        return reply.status(400).send({
          success: false,
          error: { code: 'MISSING_USER_ID', message: 'User ID required' }
        });
      }
      request.userId = userId;
    }
  }, async (request, reply) => {
    const userService = require('../services/user.service');
    const quota = await userService.getQuotaInfo(request.userId);

    return {
      success: true,
      data: {
        current_usage: quota.used,
        limit: quota.limit,
        remaining: quota.remaining,
        reset_date: quota.resetDate,
        tier: quota.tier,
        next_tier_info: quota.nextTier
      }
    };
  });

  // GET /api/v1/user/analytics (Flutter dashboard)
  fastify.get('/user/analytics', {
    preHandler: async (request, reply) => {
      const userId = request.headers['x-user-id'];
      if (!userId) {
        return reply.status(400).send({
          success: false,
          error: { code: 'MISSING_USER_ID', message: 'User ID required' }
        });
      }
      request.userId = userId;
    }
  }, async (request, reply) => {
    const userService = require('../services/user.service');
    const analytics = await userService.getUserAnalytics(request.userId);

    return {
      success: true,
      data: analytics
    };
  });

  // GET /api/v1/announcement (Flutter notifications)
  fastify.get('/announcement', async (request, reply) => {
    const announcementService = require('../services/announcement.service');
    const announcement = await announcementService.getAnnouncement();

    // Format Flutter-friendly
    return {
      success: true,
      data: {
        ...announcement,
        // Ajouts pour Flutter
        show_in_app: true,
        priority: 'normal', // 'low', 'normal', 'high'
        action_button: announcement.actionUrl ? {
          text: 'Learn More',
          url: announcement.actionUrl
        } : null
      }
    };
  });

  // POST /api/v1/feedback (Flutter user feedback)
  fastify.post('/feedback', {
    schema: {
      body: {
        type: 'object',
        required: ['type', 'message'],
        properties: {
          type: { type: 'string', enum: ['bug', 'feature', 'general'] },
          message: { type: 'string', maxLength: 1000 },
          rating: { type: 'number', minimum: 1, maximum: 5 },
          recipe_id: { type: 'string' }, // Si feedback sur une recette
          device_info: {
            type: 'object',
            properties: {
              platform: { type: 'string' },
              app_version: { type: 'string' },
              os_version: { type: 'string' }
            }
          }
        }
      }
    }
  }, async (request, reply) => {
    // Log feedback pour amélioration continue
    fastify.log.info({
      event: 'user_feedback',
      userId: request.headers['x-user-id'],
      feedback: request.body
    });

    return {
      success: true,
      data: {
        message: 'Thank you for your feedback!',
        ticket_id: `FB-${Date.now()}`
      }
    };
  });

  // GET /api/v1/recipes/categories (Flutter dropdown data)
  fastify.get('/recipes/categories', async (request, reply) => {
    return {
      success: true,
      data: [
        'Main Course', 'Appetizer', 'Dessert', 'Soup', 'Salad',
        'Breakfast', 'Snack', 'Beverage', 'Side Dish'
      ]
    };
  });

  // GET /api/v1/recipes/dietary-tags (Flutter filter data)
  fastify.get('/recipes/dietary-tags', async (request, reply) => {
    return {
      success: true,
      data: [
        'Vegetarian', 'Vegan', 'Gluten-Free', 'Dairy-Free',
        'Keto', 'Low-Carb', 'High-Protein', 'Paleo'
      ]
    };
  });

  // FAVORITES
  fastify.get('/user/favorites', async (request, reply) => {
    const userId = request.headers['x-user-id'];
    const favoriteService = require('../services/favorite.service');
    const favorites = await favoriteService.getFavorites(userId);
    return { success: true, data: favorites };
  });

  fastify.post('/user/favorites', async (request, reply) => {
    const userId = request.headers['x-user-id'];
    const { recipe } = request.body;
    const favoriteService = require('../services/favorite.service');
    const favorites = await favoriteService.addFavorite(userId, recipe);
    return { success: true, data: favorites };
  });

  fastify.delete('/user/favorites/:recipeId', async (request, reply) => {
    const userId = request.headers['x-user-id'];
    const { recipeId } = request.params;
    const favoriteService = require('../services/favorite.service');
    const favorites = await favoriteService.removeFavorite(userId, recipeId);
    return { success: true, data: favorites };
  });
}

module.exports = videoRoutes;
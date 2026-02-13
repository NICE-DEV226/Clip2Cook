const fastify = require('fastify')({
  logger: process.env.NODE_ENV !== 'test'
});
const path = require('path');
require('dotenv').config();

const supabase = require('./services/supabase');
const userService = require('./services/user.service');
const configService = require('./services/config.service');

// PILLAR 1: Security Headers (Helmet)
fastify.register(require('@fastify/helmet'), {
  contentSecurityPolicy: false
});

// PILLAR 2: Rate Limiting
fastify.register(require('@fastify/rate-limit'), {
  max: 20,
  timeWindow: '1 minute'
});

fastify.register(require('@fastify/multipart'), {
  limits: {
    fileSize: 100 * 1024 * 1024 // 100MB
  }
});

// Register CORS (Flutter mobile-optimized)
// Flutter mobile apps don't send Origin headers, so we allow all origins.
// Rate limiting + API key auth provide the real protection layer.
fastify.register(require('@fastify/cors'), {
  origin: true, // Accept all origins (mobile apps don't send Origin)
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'x-api-key', 'x-user-id', 'x-admin-key', 'x-app-version'],
  credentials: true
});

/**
 * PRODUCTION HOOK (Authorization, Quotas, Maintenance)
 * Supabase Auth: Validates JWT tokens from Flutter's Supabase SDK
 * Fallback: API key authentication for simple integrations
 */
fastify.addHook('preHandler', async (request, reply) => {
  const url = request.url;
  const config = await configService.getConfig();

  // 1. MAINTENANCE GATE (Global check)
  if (config.maintenanceMode && !url.startsWith('/api/v1/admin')) {
    return reply.status(503).send({
      success: false,
      error: {
        code: 'MAINTENANCE_MODE',
        message: config.maintenanceMessage
      }
    });
  }

  // 2. ADMIN SECURITY (API key-based)
  if (url.startsWith('/api/v1/admin')) {
    const adminKey = request.headers['x-admin-key'];
    const validAdminKey = process.env.ADMIN_API_KEY;

    if (!adminKey || adminKey !== validAdminKey) {
      return reply.status(401).send({
        success: false,
        error: { code: 'UNAUTHORIZED_ADMIN', message: 'Admin Key required' }
      });
    }
    return;
  }

  // 3. UNIFIED APP SECURITY & QUOTAS (for /analyze-video and /upload)
  if (url.startsWith('/api/v1/analyze-video') || url.startsWith('/api/v1/upload')) {
    let userId = null;

    // Method 1: Supabase JWT (Flutter standard — preferred)
    const bearerToken = request.headers['authorization']?.replace('Bearer ', '');
    if (bearerToken) {
      try {
        const { data: { user }, error } = await supabase.auth.getUser(bearerToken);
        if (error || !user) {
          return reply.status(401).send({
            success: false,
            error: { code: 'INVALID_TOKEN', message: 'Invalid or expired authentication token' }
          });
        }
        userId = user.id;
      } catch (authError) {
        console.error('Supabase auth verification failed:', authError.message);
        return reply.status(401).send({
          success: false,
          error: { code: 'AUTH_FAILED', message: 'Authentication verification failed' }
        });
      }
    }

    // Method 2: API Key fallback
    if (!userId) {
      const apiKey = request.headers['x-api-key'];
      const validApiKey = process.env.SECURE_API_KEY;

      if (!apiKey || apiKey !== validApiKey) {
        // Only require API key if no Bearer token was provided
        if (!bearerToken) {
          return reply.status(401).send({
            success: false,
            error: { code: 'UNAUTHORIZED', message: 'Valid Bearer token or API Key required' }
          });
        }
      }

      userId = request.headers['x-user-id'];
    }

    if (!userId) {
      return reply.status(400).send({
        success: false,
        error: { code: 'MISSING_USER_ID', message: 'User identification required' }
      });
    }

    const quota = await userService.canProcess(userId);

    if (!quota.allowed) {
      return reply.status(402).send({
        success: false,
        error: {
          code: 'QUOTA_EXCEEDED',
          message: `Limite de ${quota.limit} analyses atteinte. Passez à la version Premium pour continuer !`,
          currentTier: quota.tier
        }
      });
    }

    request.validatedUserId = userId;
  }
});

// Register routes
fastify.register(require('./routes/video.routes'), { prefix: '/api/v1' });
fastify.register(require('./routes/recipe.routes'), { prefix: '/api/v1/recipes' });
fastify.register(require('./routes/admin.routes'), { prefix: '/api/v1/admin' });

// PUBLIC CONFIG ENDPOINT (For Flutter)
fastify.get('/api/v1/config/public', async (request, reply) => {
  const config = await configService.getConfig();
  return {
    success: true,
    data: {
      minAppVersion: config.minAppVersion,
      freeAnalysisLimit: config.freeAnalysisLimit,
      maintenanceMode: config.maintenanceMode,
      supportedPlatforms: ['youtube', 'tiktok'],
      supportedLanguages: ['fr', 'en'],
      maxVideoSizeMB: 100,
      estimatedProcessingTime: '30-90 seconds',
      apiVersion: '1.0.0'
    }
  };
});

// FLUTTER APP VERSION CHECK
fastify.get('/api/v1/version/check', async (request, reply) => {
  const appVersion = request.headers['x-app-version'];
  const config = await configService.getConfig();

  const isSupported = !config.minAppVersion ||
    compareVersions(appVersion, config.minAppVersion) >= 0;

  return {
    success: true,
    data: {
      isSupported,
      currentVersion: appVersion,
      minRequiredVersion: config.minAppVersion,
      updateRequired: !isSupported,
      updateMessage: isSupported ? null : 'Please update your app to continue'
    }
  };
});

// Helper function for version comparison
function compareVersions(version1, version2) {
  if (!version1 || !version2) return 0;

  const v1parts = version1.split('.').map(Number);
  const v2parts = version2.split('.').map(Number);
  const maxLength = Math.max(v1parts.length, v2parts.length);

  for (let i = 0; i < maxLength; i++) {
    const v1part = v1parts[i] || 0;
    const v2part = v2parts[i] || 0;

    if (v1part > v2part) return 1;
    if (v1part < v2part) return -1;
  }
  return 0;
}

// PROCESSING STATUS ENDPOINT (pour progress tracking)
fastify.get('/api/v1/processing/:jobId/status', async (request, reply) => {
  // TODO: Implement with Redis or in-memory store
  return {
    success: true,
    data: {
      jobId: request.params.jobId,
      status: 'processing',
      progress: 45,
      estimatedTimeRemaining: 30,
      currentStep: 'Analyzing audio content...'
    }
  };
});

// Global error handler
fastify.setErrorHandler((error, request, reply) => {
  fastify.log.error(error);

  if (error.statusCode === 429) {
    return reply.status(429).send({
      success: false,
      error: { code: 'RATE_LIMIT_EXCEEDED', message: 'Too many requests.' }
    });
  }

  const statusCode = error.statusCode || 500;
  reply.status(statusCode).send({
    success: false,
    error: {
      code: error.code || 'INTERNAL_ERROR',
      message: process.env.NODE_ENV === 'production'
        ? 'An unexpected error occurred'
        : error.message || 'An unexpected error occurred'
    }
  });
});

fastify.get('/health', async (request, reply) => {
  return {
    status: 'ok',
    timestamp: new Date().toISOString(),
    version: '1.0.0',
    environment: process.env.NODE_ENV || 'development'
  };
});

const start = async () => {
  try {
    const port = process.env.PORT || 3000;
    const host = process.env.HOST || '0.0.0.0';
    await fastify.listen({ port, host });
    fastify.log.info(`Server listening on ${host}:${port}`);
  } catch (err) {
    fastify.log.error(err);
    process.exit(1);
  }
};

// Graceful shutdown
process.on('SIGINT', async () => {
  await fastify.close();
  process.exit(0);
});

process.on('SIGTERM', async () => {
  await fastify.close();
  process.exit(0);
});

// Export for testing
module.exports = fastify;

if (require.main === module) {
  start();
}
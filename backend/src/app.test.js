const request = require('supertest');
const app = require('./app');

// Mock services
jest.mock('./services/analyzeVideo.service', () => ({
  analyzeVideo: jest.fn()
}));

jest.mock('./services/supabase', () => ({
  auth: {
    getUser: jest.fn()
  }
}));

jest.mock('./services/user.service', () => ({
  canProcess: jest.fn(),
  trackUsage: jest.fn(),
  getQuotaInfo: jest.fn(),
  Tiers: { FREE: 'FREE', PRO: 'PRO' }
}));

const { analyzeVideo } = require('./services/analyzeVideo.service');
const supabase = require('./services/supabase');
const userService = require('./services/user.service');

describe('App Setup', () => {
  beforeAll(async () => {
    await app.ready();
    // Default mock behavior for auth
    supabase.auth.getUser.mockResolvedValue({ data: { user: { id: 'test-user-id' } }, error: null });
    userService.canProcess.mockResolvedValue({ allowed: true, limit: 3, tier: 'FREE' });
    userService.getQuotaInfo.mockResolvedValue({ remaining: 2, limit: 3, used: 1 });
  });

  afterAll(async () => {
    await app.close();
  });

  beforeEach(() => {
    jest.clearAllMocks();
    // Reset defaults
    supabase.auth.getUser.mockResolvedValue({ data: { user: { id: 'test-user-id' } }, error: null });
    userService.canProcess.mockResolvedValue({ allowed: true, limit: 3, tier: 'FREE' });
    userService.getQuotaInfo.mockResolvedValue({ remaining: 2, limit: 3, used: 1 });
  });

  test('should respond to health check', async () => {
    const response = await request(app.server)
      .get('/health')
      .expect(200);

    expect(response.body).toHaveProperty('status', 'ok');
    expect(response.body).toHaveProperty('timestamp');
  });

  test('should handle CORS', async () => {
    const response = await request(app.server)
      .options('/health')
      .set('Origin', 'http://localhost:3000')
      .set('Access-Control-Request-Method', 'GET')
      .expect(204);

    expect(response.headers).toHaveProperty('access-control-allow-origin');
  });

  test('should return 404 for unknown routes', async () => {
    await request(app.server)
      .get('/unknown-route')
      .expect(404);
  });

  test('should validate request body schema', async () => {
    // Missing required fields
    await request(app.server)
      .post('/api/v1/analyze-video')
      .set('Authorization', 'Bearer valid-test-token')
      .send({})
      .expect(400);

    // Invalid language
    await request(app.server)
      .post('/api/v1/analyze-video')
      .set('Authorization', 'Bearer valid-test-token')
      .send({ video_url: 'https://youtube.com/watch?v=test', language: 'invalid' })
      .expect(400);
  });

  test('should return success response for valid request', async () => {
    const mockRecipeData = {
      recipe_name: 'Test Recipe',
      ingredients: [{ name: 'Flour', quantity: '2 cups' }],
      steps: ['Mix ingredients'],
      calories: { total: 500, per_serving: 250, method: 'estimated' },
      similar_meals: ['Pasta', 'Bread']
    };

    analyzeVideo.mockResolvedValue(mockRecipeData);

    const response = await request(app.server)
      .post('/api/v1/analyze-video')
      .set('Authorization', 'Bearer valid-test-token')
      .send({
        video_url: 'https://youtube.com/watch?v=test123',
        language: 'en'
      })
      .expect(200);

    expect(response.body.success).toBe(true);
    expect(response.body.data.recipe.title).toBe(mockRecipeData.recipe_name);
    expect(response.body.data.recipe.videoUrl).toBe('https://youtube.com/watch?v=test123');
    expect(response.body.meta).toHaveProperty('quota_remaining');
  });

  test('should return proper error response for service failures', async () => {
    const error = new Error('Video is unavailable');
    error.code = 'VIDEO_UNAVAILABLE';
    analyzeVideo.mockRejectedValue(error);

    const response = await request(app.server)
      .post('/api/v1/analyze-video')
      .set('Authorization', 'Bearer valid-test-token')
      .send({
        video_url: 'https://youtube.com/watch?v=test',
        language: 'en'
      })
      .expect(404);

    expect(response.body.success).toBe(false);
    expect(response.body.error.code).toBe('VIDEO_UNAVAILABLE');
    expect(response.body.error.message).toContain('video is not accessible'); // English friendly message
  });

  test('should return 400 for invalid URL errors', async () => {
    const error = new Error('Invalid or unsupported video URL');
    error.code = 'INVALID_URL';
    analyzeVideo.mockRejectedValue(error);

    const response = await request(app.server)
      .post('/api/v1/analyze-video')
      .set('Authorization', 'Bearer valid-test-token')
      .send({
        video_url: 'https://youtube.com/watch?v=test',
        language: 'en'
      })
      .expect(400);

    expect(response.body.success).toBe(false);
    expect(response.body.error.code).toBe('INVALID_URL');
  });

  test('should return 504 for timeout errors', async () => {
    const error = new Error('Processing timeout exceeded');
    error.code = 'TIMEOUT';
    analyzeVideo.mockRejectedValue(error);

    const response = await request(app.server)
      .post('/api/v1/analyze-video')
      .set('Authorization', 'Bearer valid-test-token')
      .send({
        video_url: 'https://youtube.com/watch?v=test',
        language: 'fr'
      })
      .expect(504);

    expect(response.body.success).toBe(false);
    expect(response.body.error.code).toBe('TIMEOUT');
  });
});
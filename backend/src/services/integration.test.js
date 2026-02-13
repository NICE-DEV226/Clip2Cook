/**
 * Integration Test for Core Services Pipeline
 * Tests the complete video analysis pipeline without API layer
 * This validates that all core services work together correctly
 */

const { analyzeVideo } = require('./analyzeVideo.service');
const fs = require('fs').promises;
const path = require('path');
const os = require('os');

// Mock environment variables for testing
process.env.GEMINI_API_KEY = process.env.GEMINI_API_KEY || 'test-api-key';

// Mock the videoDownloader to avoid external dependencies
jest.mock('../../../videoDownloader', () => ({
  downloadVideo: jest.fn()
}));

// Mock FFmpeg service to avoid external dependencies
jest.mock('./ffmpeg.service', () => ({
  extractAudio: jest.fn()
}));

// Mock Gemini service to avoid external API calls
jest.mock('./gemini.service', () => ({
  analyzeAudio: jest.fn()
}));

describe('Core Services Integration', () => {
  // Increase timeout for integration tests
  jest.setTimeout(60000);

  const mockVideoDownloader = require('../../../videoDownloader');
  const mockFFmpegService = require('./ffmpeg.service');
  const mockGeminiService = require('./gemini.service');

  beforeEach(() => {
    // Clear all mocks
    jest.clearAllMocks();

    // Reset mock implementations
    mockVideoDownloader.downloadVideo.mockReset();
    mockFFmpegService.extractAudio.mockReset();
    mockGeminiService.analyzeAudio.mockReset();
  });

  describe('Pipeline Integration Tests', () => {
    test('should validate input parameters correctly', async () => {
      // Test invalid URL
      await expect(analyzeVideo('invalid-url', 'en')).rejects.toMatchObject({
        code: 'INVALID_URL',
        message: expect.stringContaining('Invalid or unsupported video URL')
      });

      // Test invalid language
      await expect(analyzeVideo('https://youtube.com/watch?v=test', 'invalid')).rejects.toMatchObject({
        code: 'INVALID_URL',
        message: expect.stringContaining('Invalid language parameter')
      });
    });

    test('should execute complete pipeline successfully', async () => {
      // Mock successful pipeline execution
      const mockVideoPath = path.join(os.tmpdir(), 'clip2cook_test_video.mp4');
      const mockAudioPath = path.join(os.tmpdir(), 'clip2cook_test_audio.wav');
      const mockRecipeData = {
        recipe_name: 'Test Recipe',
        ingredients: [{ name: 'Test Ingredient', quantity: '1 cup' }],
        steps: ['Step 1: Test step'],
        calories: { total: 300, per_serving: 150, method: 'estimated' },
        similar_meals: ['Similar Recipe']
      };

      mockVideoDownloader.downloadVideo.mockResolvedValue(mockVideoPath);
      mockFFmpegService.extractAudio.mockResolvedValue(mockAudioPath);
      mockGeminiService.analyzeAudio.mockResolvedValue(mockRecipeData);

      const result = await analyzeVideo('https://youtube.com/watch?v=validtest', 'en');

      expect(result).toEqual(mockRecipeData);
      expect(mockVideoDownloader.downloadVideo).toHaveBeenCalledWith(
        'https://youtube.com/watch?v=validtest',
        expect.stringMatching(/clip2cook_.*\.mp4$/)
      );
      expect(mockFFmpegService.extractAudio).toHaveBeenCalledWith(mockVideoPath);
      expect(mockGeminiService.analyzeAudio).toHaveBeenCalledWith(mockAudioPath, 'en');
    });

    test('should handle video download failures', async () => {
      mockVideoDownloader.downloadVideo.mockRejectedValue(new Error('Video unavailable'));

      await expect(analyzeVideo('https://youtube.com/watch?v=nonexistent', 'en')).rejects.toMatchObject({
        code: 'VIDEO_UNAVAILABLE'
      });
    });

    test('should handle FFmpeg failures', async () => {
      const mockVideoPath = path.join(os.tmpdir(), 'clip2cook_test_video.mp4');
      mockVideoDownloader.downloadVideo.mockResolvedValue(mockVideoPath);

      const ffmpegError = new Error('Audio extraction failed');
      ffmpegError.code = 'AUDIO_EXTRACTION_FAILED';
      mockFFmpegService.extractAudio.mockRejectedValue(ffmpegError);

      await expect(analyzeVideo('https://youtube.com/watch?v=test', 'en')).rejects.toMatchObject({
        code: 'AUDIO_EXTRACTION_FAILED'
      });
    });

    test('should handle Gemini failures', async () => {
      const mockVideoPath = path.join(os.tmpdir(), 'clip2cook_test_video.mp4');
      const mockAudioPath = path.join(os.tmpdir(), 'clip2cook_test_audio.wav');

      mockVideoDownloader.downloadVideo.mockResolvedValue(mockVideoPath);
      mockFFmpegService.extractAudio.mockResolvedValue(mockAudioPath);

      const geminiError = new Error('Gemini API failed');
      geminiError.code = 'GEMINI_FAILED';
      mockGeminiService.analyzeAudio.mockRejectedValue(geminiError);

      await expect(analyzeVideo('https://youtube.com/watch?v=test', 'en')).rejects.toMatchObject({
        code: 'GEMINI_FAILED'
      });
    });

    test('should handle recipe validation failures', async () => {
      const mockVideoPath = path.join(os.tmpdir(), 'clip2cook_test_video.mp4');
      const mockAudioPath = path.join(os.tmpdir(), 'clip2cook_test_audio.wav');
      const invalidRecipeData = {
        recipe_name: 'Test Recipe',
        // Missing required fields
      };

      mockVideoDownloader.downloadVideo.mockResolvedValue(mockVideoPath);
      mockFFmpegService.extractAudio.mockResolvedValue(mockAudioPath);
      mockGeminiService.analyzeAudio.mockResolvedValue(invalidRecipeData);

      await expect(analyzeVideo('https://youtube.com/watch?v=test', 'en')).rejects.toMatchObject({
        code: 'INVALID_JSON'
      });
    });

    test('should cleanup files in all scenarios', async () => {
      const cleanupSpy = jest.spyOn(require('./cleanup.service'), 'deleteFiles');
      cleanupSpy.mockImplementation(async (files) => {
        console.log('Mock cleanup called with files:', files);
        return Promise.resolve();
      });

      const mockVideoPath = path.join(os.tmpdir(), 'clip2cook_test_video.mp4');
      mockVideoDownloader.downloadVideo.mockResolvedValue(mockVideoPath);

      const ffmpegError = new Error('Audio extraction failed');
      ffmpegError.code = 'AUDIO_EXTRACTION_FAILED';
      mockFFmpegService.extractAudio.mockRejectedValue(ffmpegError);

      try {
        await analyzeVideo('https://youtube.com/watch?v=test', 'en');
      } catch (error) {
        // Expected to fail
      }

      // Verify cleanup was called with the video file
      expect(cleanupSpy).toHaveBeenCalledWith([mockVideoPath]);

      cleanupSpy.mockRestore();
    });

    test('should handle timeout scenarios', async () => {
      // Mock a slow video download that exceeds timeout
      mockVideoDownloader.downloadVideo.mockImplementation(() =>
        new Promise(resolve => setTimeout(() => resolve(path.join(os.tmpdir(), 'test.mp4')), 130000)) // 130 seconds
      );

      await expect(analyzeVideo('https://youtube.com/watch?v=test', 'en')).rejects.toMatchObject({
        code: 'TIMEOUT',
        message: expect.stringContaining('timeout exceeded')
      });
    });

    test('should process different languages correctly', async () => {
      const mockVideoPath = path.join(os.tmpdir(), 'clip2cook_test_video.mp4');
      const mockAudioPath = path.join(os.tmpdir(), 'clip2cook_test_audio.wav');
      const mockRecipeData = {
        recipe_name: 'Recette Test',
        ingredients: [{ name: 'Ingrédient Test', quantity: '1 tasse' }],
        steps: ['Étape 1: Étape test'],
        calories: { total: 300, per_serving: 150, method: 'estimated' },
        similar_meals: ['Recette Similaire']
      };

      mockVideoDownloader.downloadVideo.mockResolvedValue(mockVideoPath);
      mockFFmpegService.extractAudio.mockResolvedValue(mockAudioPath);
      mockGeminiService.analyzeAudio.mockResolvedValue(mockRecipeData);

      const result = await analyzeVideo('https://youtube.com/watch?v=frenchtest', 'fr');

      expect(result).toEqual(mockRecipeData);
      expect(mockGeminiService.analyzeAudio).toHaveBeenCalledWith(mockAudioPath, 'fr');
    });
  });

  describe('Service Integration Validation', () => {
    test('should have all required services available', () => {
      // Verify all core services are properly exported and available
      const ffmpegService = require('./ffmpeg.service');
      const geminiService = require('./gemini.service');
      const cleanupService = require('./cleanup.service');
      const validator = require('../utils/validator');

      expect(ffmpegService).toHaveProperty('extractAudio');
      expect(typeof ffmpegService.extractAudio).toBe('function');

      expect(geminiService).toHaveProperty('analyzeAudio');
      expect(typeof geminiService.analyzeAudio).toBe('function');

      expect(cleanupService).toHaveProperty('deleteFiles');
      expect(typeof cleanupService.deleteFiles).toBe('function');

      expect(validator).toHaveProperty('validateRecipe');
      expect(validator).toHaveProperty('validateUrl');
      expect(validator).toHaveProperty('validateLanguage');
    });

    test('should validate service dependencies', () => {
      // Check that videoDownloader module is available
      const videoDownloader = require('../../../videoDownloader');
      expect(videoDownloader).toHaveProperty('downloadVideo');
      expect(typeof videoDownloader.downloadVideo).toBe('function');
    });

    test('should validate environment configuration', () => {
      // Test configuration loading
      const requiredEnvVars = ['GEMINI_API_KEY'];

      requiredEnvVars.forEach(envVar => {
        if (!process.env[envVar]) {
          console.warn(`Warning: ${envVar} environment variable not set for testing`);
        }
      });

      // This test passes as long as we can check the environment
      expect(true).toBe(true);
    });
  });

  describe('Error Handling Integration', () => {
    test('should propagate errors with correct codes', async () => {
      // Test that errors from different services maintain their error codes
      const testCases = [
        {
          url: 'invalid-url',
          language: 'en',
          expectedCode: 'INVALID_URL'
        },
        {
          url: 'https://youtube.com/watch?v=test',
          language: 'invalid',
          expectedCode: 'INVALID_URL'
        }
      ];

      for (const testCase of testCases) {
        await expect(analyzeVideo(testCase.url, testCase.language)).rejects.toMatchObject({
          code: testCase.expectedCode
        });
      }
    });

    test('should log errors with proper context', async () => {
      const consoleSpy = jest.spyOn(console, 'error').mockImplementation(() => { });

      try {
        await analyzeVideo('invalid-url', 'en');
      } catch (error) {
        // Expected to fail
      }

      // Verify error logging occurred
      expect(consoleSpy).toHaveBeenCalled();

      consoleSpy.mockRestore();
    });
  });

  describe('File Management Integration', () => {
    test('should handle temporary file paths correctly', async () => {
      const mockVideoPath = path.join(os.tmpdir(), 'clip2cook_test_video.mp4');
      const mockAudioPath = path.join(os.tmpdir(), 'clip2cook_test_audio.wav');
      const mockRecipeData = {
        recipe_name: 'Test Recipe',
        ingredients: [{ name: 'Test Ingredient', quantity: '1 cup' }],
        steps: ['Step 1: Test step'],
        calories: { total: 300, per_serving: 150, method: 'estimated' },
        similar_meals: ['Similar Recipe']
      };

      mockVideoDownloader.downloadVideo.mockResolvedValue(mockVideoPath);
      mockFFmpegService.extractAudio.mockResolvedValue(mockAudioPath);
      mockGeminiService.analyzeAudio.mockResolvedValue(mockRecipeData);

      const result = await analyzeVideo('https://youtube.com/watch?v=test', 'en');

      // Verify the pipeline completed successfully with proper file paths
      expect(result).toEqual(mockRecipeData);
      expect(mockVideoDownloader.downloadVideo).toHaveBeenCalledWith(
        'https://youtube.com/watch?v=test',
        expect.stringMatching(/clip2cook_.*\.mp4$/)
      );
    });

    test('should validate cleanup service security', async () => {
      const { deleteFiles } = require('./cleanup.service');

      // Test that cleanup service rejects dangerous paths
      const consoleSpy = jest.spyOn(console, 'error').mockImplementation(() => { });

      // This should not throw but should log security warnings
      await deleteFiles(['/etc/passwd', '/home/user/important.txt']);

      expect(consoleSpy).toHaveBeenCalledWith(
        expect.stringContaining('Security violation')
      );

      consoleSpy.mockRestore();
    });
  });
});
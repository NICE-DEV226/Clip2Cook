const fc = require('fast-check');
const path = require('path');

// Mock all external dependencies before importing the service
jest.mock('../../../videoDownloader', () => ({
  downloadVideo: jest.fn()
}));
jest.mock('./ffmpeg.service', () => ({
  extractAudio: jest.fn()
}));
jest.mock('./gemini.service', () => ({
  analyzeAudio: jest.fn()
}));
jest.mock('./cleanup.service', () => ({
  deleteFiles: jest.fn()
}));

const { analyzeVideo } = require('./analyzeVideo.service');
const { downloadVideo } = require('../../../videoDownloader');
const { extractAudio } = require('./ffmpeg.service');
const { analyzeAudio } = require('./gemini.service');
const { deleteFiles } = require('./cleanup.service');
const os = require('os');

/**
 * Property-Based Tests for Pipeline Orchestration
 * Feature: clip2cook-backend
 * Validates: Requirements 1.1, 1.2, 1.3, 1.5, 7.1, 7.2, 7.3, 7.4
 */

describe('Pipeline Orchestration Property Tests', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    jest.setTimeout(10000); // 10 second timeout for property tests
  });

  /**
   * Property 1: Video Download Platform Detection
   * For any valid YouTube or TikTok URL, the system should correctly identify the platform 
   * and use the appropriate VideoDownloader method to produce a video file in /tmp
   * Validates: Requirements 1.1, 1.2
   */
  describe('Property 1: Video Download Platform Detection', () => {
    test('should correctly process valid YouTube and TikTok URLs', async () => {
      await fc.assert(fc.asyncProperty(
        fc.oneof(
          // YouTube URL patterns
          fc.record({
            platform: fc.constant('youtube'),
            url: fc.oneof(
              fc.string({ minLength: 1 }).map(id => `https://www.youtube.com/watch?v=${id}`),
              fc.string({ minLength: 1 }).map(id => `https://youtu.be/${id}`),
              fc.string({ minLength: 1 }).map(id => `https://youtube.com/shorts/${id}`),
              fc.string({ minLength: 1 }).map(id => `https://m.youtube.com/watch?v=${id}`)
            )
          }),
          // TikTok URL patterns  
          fc.record({
            platform: fc.constant('tiktok'),
            url: fc.oneof(
              fc.string({ minLength: 1 }).map(user => `https://www.tiktok.com/@${user}/video/123456789`),
              fc.string({ minLength: 1 }).map(id => `https://vm.tiktok.com/${id}`),
              fc.string({ minLength: 1 }).map(user => `https://tiktok.com/@${user}/video/987654321`)
            )
          })
        ),
        fc.constantFrom('fr', 'en'),
        async ({ platform, url }, language) => {
          // Setup mocks for successful pipeline
          const mockVideoPath = path.join(os.tmpdir(), `clip2cook_test_${Date.now()}.mp4`);
          const mockAudioPath = path.join(os.tmpdir(), `clip2cook_test_${Date.now()}_audio.wav`);
          const mockRecipeData = {
            recipe_name: 'Test Recipe',
            ingredients: [{ name: 'Test Ingredient', quantity: '1 cup' }],
            steps: ['Test step 1', 'Test step 2'],
            calories: { total: 300, per_serving: 150, method: 'estimated' },
            similar_meals: ['Similar meal 1']
          };

          downloadVideo.mockResolvedValue(mockVideoPath);
          extractAudio.mockResolvedValue(mockAudioPath);
          analyzeAudio.mockResolvedValue(mockRecipeData);
          deleteFiles.mockResolvedValue();

          const result = await analyzeVideo(url, language);

          // Verify the pipeline was executed correctly
          expect(downloadVideo).toHaveBeenCalledWith(url, expect.stringMatching(/[\\\/]tmp[\\\/]clip2cook_.*\.mp4$/));
          expect(extractAudio).toHaveBeenCalledWith(mockVideoPath);
          expect(analyzeAudio).toHaveBeenCalledWith(mockAudioPath, language);
          expect(deleteFiles).toHaveBeenCalledWith(expect.arrayContaining([mockVideoPath, mockAudioPath]));
          expect(result).toEqual(mockRecipeData);
        }
      ), { numRuns: 5 });
    });
  });

  /**
   * Property 2: Invalid URL Error Handling
   * For any invalid or malformed URL, the system should return an error with code "INVALID_URL" 
   * without creating any temporary files
   * Validates: Requirements 1.3
   */
  describe('Property 2: Invalid URL Error Handling', () => {
    test('should reject invalid URLs without creating files', async () => {
      await fc.assert(fc.asyncProperty(
        fc.oneof(
          fc.string().filter(s => !s.includes('youtube') && !s.includes('tiktok') && s.length > 0),
          fc.constant('not-a-url'),
          fc.constant('http://invalid-domain.com/video'),
          fc.constant('https://facebook.com/video/123'),
          fc.integer().map(n => n.toString())
        ),
        fc.constantFrom('fr', 'en'),
        async (invalidUrl, language) => {
          await expect(analyzeVideo(invalidUrl, language)).rejects.toMatchObject({
            code: 'INVALID_URL'
          });

          // Verify no external services were called
          expect(downloadVideo).not.toHaveBeenCalled();
          expect(extractAudio).not.toHaveBeenCalled();
          expect(analyzeAudio).not.toHaveBeenCalled();
          // Cleanup should still be called but with empty array (since no files were created)
          expect(deleteFiles).toHaveBeenCalledWith([]);
        }
      ), { numRuns: 5 });
    });
  });

  /**
   * Property 3: Unique Filename Generation
   * For any concurrent processing requests, the system should generate unique filenames 
   * for both video and audio files to prevent conflicts
   * Validates: Requirements 1.5, 2.5
   */
  describe('Property 3: Unique Filename Generation', () => {
    test('should generate unique filenames for concurrent requests', async () => {
      await fc.assert(fc.asyncProperty(
        fc.array(fc.constantFrom(
          'https://www.youtube.com/watch?v=test1',
          'https://www.youtube.com/watch?v=test2',
          'https://tiktok.com/@user/video/123',
          'https://tiktok.com/@user/video/456'
        ), { minLength: 2, maxLength: 5 }),
        fc.constantFrom('fr', 'en'),
        async (urls, language) => {
          const generatedPaths = new Set();

          // Mock to capture generated paths
          downloadVideo.mockImplementation((url, outputPath) => {
            generatedPaths.add(outputPath);
            return Promise.resolve(outputPath);
          });

          extractAudio.mockImplementation((videoPath) => {
            const audioPath = videoPath.replace('.mp4', '_audio.wav');
            generatedPaths.add(audioPath);
            return Promise.resolve(audioPath);
          });

          analyzeAudio.mockResolvedValue({
            recipe_name: 'Test Recipe',
            ingredients: [{ name: 'Test', quantity: '1' }],
            steps: ['Step 1'],
            calories: { total: 100, per_serving: 100, method: 'estimated' },
            similar_meals: []
          });
          deleteFiles.mockResolvedValue();

          // Process all URLs concurrently
          const promises = urls.map(url => analyzeVideo(url, language));
          await Promise.all(promises);

          // Verify all generated paths are unique
          expect(generatedPaths.size).toBe(urls.length * 2); // video + audio for each URL

          // Verify all paths follow the expected pattern (handle both Windows and Unix paths)
          for (const filePath of generatedPaths) {
            expect(filePath).toMatch(/clip2cook_[a-f0-9-]+(_audio)?\.(mp4|wav)$/);
          }
        }
      ), { numRuns: 3 });
    });
  });

  /**
   * Property 15: Pipeline Execution Order
   * For any video analysis request, the orchestrator should execute steps in strict order 
   * (download, extract audio, analyze, validate, cleanup) and trigger cleanup immediately when any step fails
   * Validates: Requirements 7.1, 7.2
   */
  describe('Property 15: Pipeline Execution Order', () => {
    test('should execute pipeline steps in correct order', async () => {
      await fc.assert(fc.asyncProperty(
        fc.constantFrom(
          'https://www.youtube.com/watch?v=test',
          'https://tiktok.com/@user/video/123'
        ),
        fc.constantFrom('fr', 'en'),
        async (url, language) => {
          const executionOrder = [];

          downloadVideo.mockImplementation(async () => {
            executionOrder.push('download');
            return path.join(os.tmpdir(), 'test.mp4');
          });

          extractAudio.mockImplementation(async () => {
            executionOrder.push('extract');
            return path.join(os.tmpdir(), 'test_audio.wav');
          });

          analyzeAudio.mockImplementation(async () => {
            executionOrder.push('analyze');
            return {
              recipe_name: 'Test',
              ingredients: [{ name: 'Test', quantity: '1' }],
              steps: ['Step 1'],
              calories: { total: 100, per_serving: 100, method: 'estimated' },
              similar_meals: []
            };
          });

          deleteFiles.mockImplementation(async () => {
            executionOrder.push('cleanup');
          });

          await analyzeVideo(url, language);

          // Verify strict execution order
          expect(executionOrder).toEqual(['download', 'extract', 'analyze', 'cleanup']);
        }
      ), { numRuns: 3 });
    });

    test('should trigger cleanup immediately when any step fails', async () => {
      await fc.assert(fc.asyncProperty(
        fc.constantFrom(
          'https://www.youtube.com/watch?v=test',
          'https://tiktok.com/@user/video/123'
        ),
        fc.constantFrom('fr', 'en'),
        fc.constantFrom('download', 'extract', 'analyze'),
        async (url, language, failureStep) => {
          const executionOrder = [];
          let cleanupCalled = false;

          downloadVideo.mockImplementation(async () => {
            executionOrder.push('download');
            if (failureStep === 'download') {
              throw new Error('Download failed');
            }
            return path.join(os.tmpdir(), 'test.mp4');
          });

          extractAudio.mockImplementation(async () => {
            executionOrder.push('extract');
            if (failureStep === 'extract') {
              const error = new Error('Extract failed');
              error.code = 'AUDIO_EXTRACTION_FAILED';
              throw error;
            }
            return path.join(os.tmpdir(), 'test_audio.wav');
          });

          analyzeAudio.mockImplementation(async () => {
            executionOrder.push('analyze');
            if (failureStep === 'analyze') {
              const error = new Error('Analyze failed');
              error.code = 'GEMINI_FAILED';
              throw error;
            }
            return {
              recipe_name: 'Test',
              ingredients: [{ name: 'Test', quantity: '1' }],
              steps: ['Step 1'],
              calories: { total: 100, per_serving: 100, method: 'estimated' },
              similar_meals: []
            };
          });

          deleteFiles.mockImplementation(async () => {
            cleanupCalled = true;
          });

          await expect(analyzeVideo(url, language)).rejects.toThrow();

          // Verify cleanup was called even after failure
          expect(cleanupCalled).toBe(true);
          expect(deleteFiles).toHaveBeenCalled();
        }
      ), { numRuns: 5 });
    });
  });

  /**
   * Property 16: Timeout Management
   * For any processing request exceeding 120 seconds, the system should terminate the operation 
   * and return an error with code "TIMEOUT"
   * Validates: Requirements 7.3, 7.4
   */
  describe('Property 16: Timeout Management', () => {
    test('should timeout after 120 seconds and trigger cleanup', async () => {
      // Test timeout behavior by mocking the timeout directly
      const originalTimeout = global.setTimeout;
      const originalClearTimeout = global.clearTimeout;

      let timeoutCallback = null;
      let timeoutId = null;

      global.setTimeout = jest.fn((callback, delay) => {
        if (delay === 120000) { // Our global timeout
          timeoutCallback = callback;
          timeoutId = 'timeout-id';
          return timeoutId;
        }
        return originalTimeout(callback, delay);
      });

      global.clearTimeout = jest.fn((id) => {
        if (id === timeoutId) {
          timeoutCallback = null;
        } else {
          originalClearTimeout(id);
        }
      });

      try {
        downloadVideo.mockImplementation(async () => {
          // Simulate a long-running operation by triggering timeout
          if (timeoutCallback) {
            setTimeout(timeoutCallback, 0); // Trigger timeout immediately
          }
          return new Promise(() => { }); // Never resolve
        });

        extractAudio.mockResolvedValue(path.join(os.tmpdir(), 'test_audio.wav'));
        analyzeAudio.mockResolvedValue({
          recipe_name: 'Test',
          ingredients: [{ name: 'Test', quantity: '1' }],
          steps: ['Step 1'],
          calories: { total: 100, per_serving: 100, method: 'estimated' },
          similar_meals: []
        });
        deleteFiles.mockResolvedValue();

        await expect(analyzeVideo('https://www.youtube.com/watch?v=test', 'en')).rejects.toMatchObject({
          code: 'TIMEOUT'
        });

        // Verify cleanup was still called
        expect(deleteFiles).toHaveBeenCalled();

      } finally {
        // Restore original functions
        global.setTimeout = originalTimeout;
        global.clearTimeout = originalClearTimeout;
      }
    }, 5000); // 5 second test timeout
  });
});
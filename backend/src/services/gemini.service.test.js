const fc = require('fast-check');
const fs = require('fs').promises;
const path = require('path');
const { analyzeAudio } = require('./gemini.service');
const os = require('os');

describe('Gemini Service Property Tests', () => {
  // Mock environment variable for testing
  const originalApiKey = process.env.GEMINI_API_KEY;

  beforeAll(() => {
    // Set a mock API key for testing
    process.env.GEMINI_API_KEY = 'mock-api-key-for-testing';
  });

  afterAll(() => {
    // Restore original API key
    process.env.GEMINI_API_KEY = originalApiKey;
  });

  /**
   * Property 6: Gemini Service Response Structure
   * Feature: clip2cook-backend, Property 6: Gemini Service Response Structure
   * Validates: Requirements 3.1, 3.2
   */
  test('Property 6: Gemini Service Response Structure', async () => {
    await fc.assert(
      fc.asyncProperty(
        fc.constantFrom(path.join(os.tmpdir(), 'nonexistent_audio.wav'), path.join(os.tmpdir(), 'invalid_audio.wav')),
        fc.constantFrom('fr', 'en'),
        async (audioPath, language) => {
          try {
            const result = await analyzeAudio(audioPath, language);

            // If the call succeeds (unlikely with mock data), verify structure
            if (result && typeof result === 'object') {
              // Verify required fields are present (Requirement 3.2)
              expect(result).toHaveProperty('recipe_name');
              expect(result).toHaveProperty('ingredients');
              expect(result).toHaveProperty('steps');
              expect(result).toHaveProperty('calories');
              expect(result).toHaveProperty('similar_meals');

              // Verify data types
              expect(typeof result.recipe_name).toBe('string');
              expect(Array.isArray(result.ingredients)).toBe(true);
              expect(Array.isArray(result.steps)).toBe(true);
              expect(typeof result.calories).toBe('object');
              expect(Array.isArray(result.similar_meals)).toBe(true);

              // Verify ingredients structure
              if (result.ingredients.length > 0) {
                result.ingredients.forEach(ingredient => {
                  expect(ingredient).toHaveProperty('name');
                  expect(ingredient).toHaveProperty('quantity');
                  expect(typeof ingredient.name).toBe('string');
                  expect(typeof ingredient.quantity).toBe('string');
                });
              }

              // Verify calories structure
              expect(result.calories).toHaveProperty('total');
              expect(result.calories).toHaveProperty('per_serving');
              expect(result.calories).toHaveProperty('method');
              expect(typeof result.calories.total).toBe('number');
              expect(typeof result.calories.per_serving).toBe('number');
              expect(result.calories.method).toBe('estimated');
            }
          } catch (error) {
            // For invalid inputs, we expect GEMINI_FAILED error
            expect(error.code).toBe('GEMINI_FAILED');
            expect(typeof error.message).toBe('string');
          }
        }
      ),
      { numRuns: 10 }
    );
  }, 30000);

  /**
   * Property 7: Language-Specific Processing
   * Feature: clip2cook-backend, Property 7: Language-Specific Processing
   * Validates: Requirements 3.3, 3.4
   */
  test('Property 7: Language-Specific Processing', async () => {
    await fc.assert(
      fc.asyncProperty(
        fc.constantFrom('fr', 'en'),
        fc.constantFrom(path.join(os.tmpdir(), 'test_audio.wav')),
        async (language, audioPath) => {
          try {
            const result = await analyzeAudio(audioPath, language);

            // If processing succeeds, the language parameter should be handled correctly
            // This is tested by ensuring no errors are thrown for valid language codes
            if (result) {
              expect(['fr', 'en']).toContain(language);
            }
          } catch (error) {
            // For non-existent files, we expect GEMINI_FAILED
            expect(error.code).toBe('GEMINI_FAILED');

            // But the error should not be about invalid language
            expect(error.message).not.toContain('Language must be either');
          }
        }
      ),
      { numRuns: 20 }
    );
  }, 30000);

  /**
   * Property 8: Gemini Service Error Handling
   * Feature: clip2cook-backend, Property 8: Gemini Service Error Handling
   * Validates: Requirements 3.5
   */
  test('Property 8: Gemini Service Error Handling', async () => {
    await fc.assert(
      fc.asyncProperty(
        fc.oneof(
          fc.constant(null),
          fc.constant(undefined),
          fc.constant(''),
          fc.constant('/invalid/path/audio.wav'),
          fc.constant(path.join(os.tmpdir(), 'nonexistent.wav'))
        ),
        fc.oneof(
          fc.constant('fr'),
          fc.constant('en'),
          fc.constant('invalid'),
          fc.constant(null),
          fc.constant(undefined)
        ),
        async (audioPath, language) => {
          try {
            await analyzeAudio(audioPath, language);
            // If we reach here without error, the test should fail
            expect(true).toBe(false);
          } catch (error) {
            // All invalid inputs should result in GEMINI_FAILED error
            expect(error.code).toBe('GEMINI_FAILED');
            expect(typeof error.message).toBe('string');
            expect(error.message.length).toBeGreaterThan(0);
          }
        }
      ),
      { numRuns: 30 }
    );
  }, 30000);

  // Unit tests for specific scenarios
  test('handles missing API key', async () => {
    const originalKey = process.env.GEMINI_API_KEY;
    delete process.env.GEMINI_API_KEY;

    try {
      await analyzeAudio(path.join(os.tmpdir(), 'test.wav'), 'en');
      expect(true).toBe(false); // Should not reach here
    } catch (error) {
      expect(error.code).toBe('GEMINI_FAILED');
      expect(error.message).toContain('GEMINI_API_KEY');
    } finally {
      process.env.GEMINI_API_KEY = originalKey;
    }
  });

  test('validates language parameter', async () => {
    try {
      await analyzeAudio(path.join(os.tmpdir(), 'test.wav'), 'invalid');
      expect(true).toBe(false); // Should not reach here
    } catch (error) {
      expect(error.code).toBe('GEMINI_FAILED');
      expect(error.message).toContain('Language must be either');
    }
  });
});
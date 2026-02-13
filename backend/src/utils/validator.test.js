/**
 * Property-based tests for Validator utility
 * Feature: clip2cook-backend
 */

const fc = require('fast-check');
const { validateRecipe, validateUrl, validateLanguage } = require('./validator');

describe('Validator Property Tests', () => {
  
  // Property 9: Recipe JSON Validation Completeness
  // **Validates: Requirements 4.1, 4.2, 4.3, 4.4**
  describe('Property 9: Recipe JSON Validation Completeness', () => {
    test('**Feature: clip2cook-backend, Property 9: Recipe JSON Validation Completeness**', () => {
      fc.assert(fc.property(
        fc.record({
          recipe_name: fc.string({ minLength: 1 }).filter(s => s.trim().length > 0),
          ingredients: fc.array(fc.record({
            name: fc.string({ minLength: 1 }).filter(s => s.trim().length > 0),
            quantity: fc.string()
          }), { minLength: 1 }),
          steps: fc.array(fc.string({ minLength: 1 }).filter(s => s.trim().length > 0), { minLength: 1 }),
          calories: fc.record({
            total: fc.nat(),
            per_serving: fc.nat(),
            method: fc.string({ minLength: 1 }).filter(s => s.trim().length > 0)
          }),
          similar_meals: fc.array(fc.string())
        }),
        (validRecipe) => {
          // For any valid recipe structure, validation should return true
          expect(validateRecipe(validRecipe)).toBe(true);
        }
      ), { numRuns: 100 });
    });

    test('should reject recipes missing required fields', () => {
      fc.assert(fc.property(
        fc.record({
          recipe_name: fc.option(fc.string({ minLength: 1 }), { nil: undefined }),
          ingredients: fc.option(fc.array(fc.record({
            name: fc.string({ minLength: 1 }),
            quantity: fc.string()
          })), { nil: undefined }),
          steps: fc.option(fc.array(fc.string({ minLength: 1 })), { nil: undefined }),
          calories: fc.option(fc.record({
            total: fc.nat(),
            per_serving: fc.nat(),
            method: fc.string({ minLength: 1 })
          }), { nil: undefined }),
          similar_meals: fc.option(fc.array(fc.string()), { nil: undefined })
        }),
        (incompleteRecipe) => {
          // If any required field is missing, validation should return false
          const hasAllFields = incompleteRecipe.recipe_name !== undefined &&
                              incompleteRecipe.ingredients !== undefined &&
                              incompleteRecipe.steps !== undefined &&
                              incompleteRecipe.calories !== undefined &&
                              incompleteRecipe.similar_meals !== undefined;
          
          if (!hasAllFields) {
            expect(validateRecipe(incompleteRecipe)).toBe(false);
          }
        }
      ), { numRuns: 100 });
    });

    test('should validate ingredients array structure', () => {
      fc.assert(fc.property(
        fc.array(fc.oneof(
          fc.record({ name: fc.string({ minLength: 1 }), quantity: fc.string() }), // valid
          fc.record({ name: fc.string({ minLength: 1 }) }), // missing quantity
          fc.record({ quantity: fc.string() }), // missing name
          fc.record({ name: fc.constant(''), quantity: fc.string() }), // empty name
          fc.string(), // not an object
          fc.constant(null) // null value
        )),
        (ingredients) => {
          const recipe = {
            recipe_name: 'Test Recipe',
            ingredients: ingredients,
            steps: ['Step 1'],
            calories: { total: 100, per_serving: 50, method: 'estimated' },
            similar_meals: []
          };

          const allIngredientsValid = ingredients.every(ing => 
            ing && typeof ing === 'object' && 
            typeof ing.name === 'string' && ing.name.trim() !== '' &&
            typeof ing.quantity === 'string'
          );

          expect(validateRecipe(recipe)).toBe(allIngredientsValid);
        }
      ), { numRuns: 100 });
    });
  });

  // Property 10: JSON Validation Error Handling
  // **Validates: Requirements 4.5**
  describe('Property 10: JSON Validation Error Handling', () => {
    test('**Feature: clip2cook-backend, Property 10: JSON Validation Error Handling**', () => {
      fc.assert(fc.property(
        fc.oneof(
          fc.constant(null),
          fc.constant(undefined),
          fc.string(),
          fc.integer(),
          fc.boolean(),
          fc.array(fc.anything()),
          fc.record({
            recipe_name: fc.oneof(fc.constant(''), fc.constant(null), fc.integer()),
            ingredients: fc.oneof(fc.string(), fc.constant(null)),
            steps: fc.oneof(fc.array(fc.constant('')), fc.constant(null)),
            calories: fc.oneof(fc.constant(null), fc.record({
              total: fc.oneof(fc.string(), fc.constant(-1)),
              per_serving: fc.oneof(fc.string(), fc.constant(-1)),
              method: fc.constant('')
            })),
            similar_meals: fc.oneof(fc.string(), fc.constant(null))
          })
        ),
        (invalidInput) => {
          // For any invalid or malformed input, validation should return false
          expect(validateRecipe(invalidInput)).toBe(false);
        }
      ), { numRuns: 100 });
    });
  });

  // Property 14: Input Validation Completeness
  // **Validates: Requirements 6.4, 6.5**
  describe('Property 14: Input Validation Completeness', () => {
    test('**Feature: clip2cook-backend, Property 14: Input Validation Completeness** - URL validation', () => {
      fc.assert(fc.property(
        fc.oneof(
          // Valid YouTube URLs
          fc.constant('https://www.youtube.com/watch?v=dQw4w9WgXcQ'),
          fc.constant('https://youtu.be/dQw4w9WgXcQ'),
          fc.constant('https://m.youtube.com/watch?v=dQw4w9WgXcQ'),
          fc.constant('https://youtube.com/shorts/dQw4w9WgXcQ'),
          // Valid TikTok URLs
          fc.constant('https://www.tiktok.com/@user/video/1234567890'),
          fc.constant('https://vm.tiktok.com/ZMeABC123/'),
          fc.constant('https://m.tiktok.com/@user/video/1234567890'),
          // Invalid URLs
          fc.string().filter(s => !s.includes('youtube.com') && !s.includes('youtu.be') && !s.includes('tiktok.com')),
          fc.constant(''),
          fc.constant('not-a-url'),
          fc.constant('https://facebook.com/video'),
          fc.integer(),
          fc.constant(null),
          fc.constant(undefined)
        ),
        (url) => {
          const result = validateUrl(url);
          
          if (typeof url === 'string' && url.length > 0) {
            try {
              const urlObj = new URL(url);
              const hostname = urlObj.hostname.toLowerCase();
              const isValidPlatform = hostname.includes('youtube.com') || 
                                    hostname.includes('youtu.be') || 
                                    hostname.includes('tiktok.com');
              
              if (isValidPlatform) {
                expect(result).toBe(true);
              } else {
                expect(result).toBe(false);
              }
            } catch {
              expect(result).toBe(false);
            }
          } else {
            expect(result).toBe(false);
          }
        }
      ), { numRuns: 100 });
    });

    test('**Feature: clip2cook-backend, Property 14: Input Validation Completeness** - Language validation', () => {
      fc.assert(fc.property(
        fc.oneof(
          fc.constant('fr'),
          fc.constant('en'),
          fc.constant('FR'),
          fc.constant('EN'),
          fc.string().filter(s => !['fr', 'en', 'FR', 'EN'].includes(s)),
          fc.integer(),
          fc.constant(null),
          fc.constant(undefined),
          fc.boolean()
        ),
        (language) => {
          const result = validateLanguage(language);
          
          if (typeof language === 'string' && ['fr', 'en'].includes(language.toLowerCase())) {
            expect(result).toBe(true);
          } else {
            expect(result).toBe(false);
          }
        }
      ), { numRuns: 100 });
    });
  });

  // Additional unit tests for specific edge cases
  describe('Unit Tests for Edge Cases', () => {
    test('should handle empty recipe name', () => {
      const recipe = {
        recipe_name: '',
        ingredients: [{ name: 'test', quantity: '1' }],
        steps: ['step 1'],
        calories: { total: 100, per_serving: 50, method: 'estimated' },
        similar_meals: []
      };
      expect(validateRecipe(recipe)).toBe(false);
    });

    test('should handle empty ingredient name', () => {
      const recipe = {
        recipe_name: 'Test Recipe',
        ingredients: [{ name: '', quantity: '1' }],
        steps: ['step 1'],
        calories: { total: 100, per_serving: 50, method: 'estimated' },
        similar_meals: []
      };
      expect(validateRecipe(recipe)).toBe(false);
    });

    test('should handle empty steps', () => {
      const recipe = {
        recipe_name: 'Test Recipe',
        ingredients: [{ name: 'test', quantity: '1' }],
        steps: [''],
        calories: { total: 100, per_serving: 50, method: 'estimated' },
        similar_meals: []
      };
      expect(validateRecipe(recipe)).toBe(false);
    });

    test('should handle negative calories', () => {
      const recipe = {
        recipe_name: 'Test Recipe',
        ingredients: [{ name: 'test', quantity: '1' }],
        steps: ['step 1'],
        calories: { total: -100, per_serving: 50, method: 'estimated' },
        similar_meals: []
      };
      expect(validateRecipe(recipe)).toBe(false);
    });

    test('should validate specific YouTube URL formats', () => {
      expect(validateUrl('https://www.youtube.com/watch?v=dQw4w9WgXcQ')).toBe(true);
      expect(validateUrl('https://youtu.be/dQw4w9WgXcQ')).toBe(true);
      expect(validateUrl('https://m.youtube.com/watch?v=dQw4w9WgXcQ')).toBe(true);
    });

    test('should validate specific TikTok URL formats', () => {
      expect(validateUrl('https://www.tiktok.com/@user/video/1234567890')).toBe(true);
      expect(validateUrl('https://vm.tiktok.com/ZMeABC123/')).toBe(true);
      expect(validateUrl('https://m.tiktok.com/@user/video/1234567890')).toBe(true);
    });

    test('should reject invalid URLs', () => {
      expect(validateUrl('https://facebook.com/video')).toBe(false);
      expect(validateUrl('not-a-url')).toBe(false);
      expect(validateUrl('')).toBe(false);
    });

    test('should validate language codes case-insensitively', () => {
      expect(validateLanguage('fr')).toBe(true);
      expect(validateLanguage('en')).toBe(true);
      expect(validateLanguage('FR')).toBe(true);
      expect(validateLanguage('EN')).toBe(true);
      expect(validateLanguage('es')).toBe(false);
      expect(validateLanguage('invalid')).toBe(false);
    });
  });
});
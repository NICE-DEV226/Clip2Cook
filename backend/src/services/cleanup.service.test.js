const fc = require('fast-check');
const fs = require('fs').promises;
const path = require('path');
const os = require('os');
const { deleteFiles, deleteFilesWithTimeout } = require('./cleanup.service');

describe('Cleanup Service Property Tests', () => {
  // Helper function to create test files
  const createTestFile = async (filePath) => {
    await fs.writeFile(filePath, 'test content');
  };

  // Helper function to check if file exists
  const fileExists = async (filePath) => {
    try {
      await fs.access(filePath);
      return true;
    } catch {
      return false;
    }
  };

  // Clean up any test files after each test
  afterEach(async () => {
    try {
      const tmpDir = os.tmpdir();
      const tmpFiles = await fs.readdir(tmpDir);
      const testFiles = tmpFiles.filter(file => file.startsWith('cleanup_test_'));
      await Promise.all(testFiles.map(file =>
        fs.unlink(path.join(tmpDir, file)).catch(() => { })
      ));
    } catch (error) {
      // Ignore cleanup errors
    }
  });

  /**
   * Property 11: Guaranteed File Cleanup
   * Feature: clip2cook-backend, Property 11: Guaranteed File Cleanup
   * Validates: Requirements 5.1, 5.2, 5.3
   */
  test('Property 11: Guaranteed File Cleanup', async () => {
    await fc.assert(
      fc.asyncProperty(
        fc.array(fc.integer({ min: 1, max: 5 }), { minLength: 1, maxLength: 5 }),
        async (fileIndices) => {
          // Create test files in /tmp directory
          const testFiles = fileIndices.map(index => path.join(os.tmpdir(), `cleanup_test_${index}_${Date.now()}.txt`));

          // Create the files
          await Promise.all(testFiles.map(createTestFile));

          // Verify files exist before cleanup
          const existsBefore = await Promise.all(testFiles.map(fileExists));
          expect(existsBefore.every(exists => exists)).toBe(true);

          // Perform cleanup
          await deleteFiles(testFiles);

          // Verify files are deleted after cleanup (Requirement 5.1, 5.2)
          const existsAfter = await Promise.all(testFiles.map(fileExists));
          expect(existsAfter.every(exists => !exists)).toBe(true);
        }
      ),
      { numRuns: 20 }
    );
  }, 30000);

  /**
   * Property 12: Cleanup Error Resilience
   * Feature: clip2cook-backend, Property 12: Cleanup Error Resilience
   * Validates: Requirements 5.4
   */
  test('Property 12: Cleanup Error Resilience', async () => {
    await fc.assert(
      fc.asyncProperty(
        fc.array(
          fc.oneof(
            fc.constant(path.join(os.tmpdir(), 'nonexistent_file.txt')),
            fc.constant(null),
            fc.constant(undefined),
            fc.constant(''),
            fc.constant('/invalid/path/file.txt'), // Outside temp dir - should be rejected
            fc.constant('/home/user/file.txt')     // Outside temp dir - should be rejected
          ),
          { minLength: 1, maxLength: 10 }
        ),
        async (invalidPaths) => {
          // The cleanup service should handle invalid paths gracefully
          // and not throw errors (Requirement 5.4)
          try {
            await deleteFiles(invalidPaths);
            // If we reach here, the cleanup was resilient to errors
            expect(true).toBe(true);
          } catch (error) {
            // Cleanup should not throw errors for invalid paths
            // Only critical security violations should throw
            if (error.message.includes('Security violation')) {
              // This is acceptable for paths outside /tmp
              expect(true).toBe(true);
            } else {
              // Other errors should not be thrown
              expect(true).toBe(false);
            }
          }
        }
      ),
      { numRuns: 30 }
    );
  }, 30000);

  // Unit tests for specific security scenarios
  test('prevents deletion outside temp directory', async () => {
    const dangerousPaths = [
      '/etc/passwd',
      '/home/user/important.txt',
      '../../../etc/hosts',
      '/root/.bashrc',
      'C:\\Windows\\System32\\config.txt'
    ];

    // Mock console.error to capture security warnings
    const originalError = console.error;
    const errorLogs = [];
    console.error = (...args) => errorLogs.push(args.join(' '));

    try {
      await deleteFiles(dangerousPaths);

      // Verify security violations were logged
      const securityViolations = errorLogs.filter(log =>
        log.includes('Security violation')
      );
      expect(securityViolations.length).toBeGreaterThan(0);

    } finally {
      console.error = originalError;
    }
  });

  test('handles mixed valid and invalid paths', async () => {
    // Create one valid test file
    const validFile = path.join(os.tmpdir(), `cleanup_test_mixed_${Date.now()}.txt`);
    await createTestFile(validFile);

    const mixedPaths = [
      validFile,                                   // Valid file in temp dir
      path.join(os.tmpdir(), 'nonexistent.txt'), // Non-existent file in temp (should not error)
      '/etc/passwd',                              // Invalid path outside temp
      null,                                       // Invalid input
      ''                                          // Invalid input
    ];

    await deleteFiles(mixedPaths);

    // Valid file should be deleted
    expect(await fileExists(validFile)).toBe(false);
  });

  test('timeout functionality works', async () => {
    const testFile = path.join(os.tmpdir(), `cleanup_test_timeout_${Date.now()}.txt`);
    await createTestFile(testFile);

    // Test with very short timeout - should still complete for single file
    await deleteFilesWithTimeout([testFile], 100);

    expect(await fileExists(testFile)).toBe(false);
  });

  test('handles empty and invalid input arrays', async () => {
    // These should not throw errors
    await deleteFiles([]);
    await deleteFiles(null);
    await deleteFiles(undefined);
    await deleteFiles('not an array');

    // Test passes if no errors are thrown
    expect(true).toBe(true);
  });
});
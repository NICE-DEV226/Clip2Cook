const fs = require('fs').promises;
const path = require('path');
const os = require('os');

/**
 * Cleanup Service for managing temporary files
 * Implements requirements 5.1, 5.2, 5.3, 5.4
 */

/**
 * Delete temporary files with security validation and error resilience
 * @param {string[]} filePaths - Array of file paths to delete
 * @returns {Promise<void>} - Resolves when cleanup is complete
 * @throws {Error} - Only throws for critical security violations
 */
const deleteFiles = async (filePaths) => {
  // Validate input
  if (!Array.isArray(filePaths)) {
    console.error('Cleanup service: filePaths must be an array');
    return;
  }

  // Filter out invalid paths and log them
  const validPaths = filePaths.filter(filePath => {
    if (!filePath || typeof filePath !== 'string') {
      console.warn('Cleanup service: Skipping invalid file path:', filePath);
      return false;
    }
    return true;
  });

  if (validPaths.length === 0) {
    console.log('Cleanup service: No valid file paths to delete');
    return;
  }

  // Process each file path
  const deletePromises = validPaths.map(async (filePath) => {
    try {
      // Security validation: only delete files in temp directory (Requirement 5.3)
      // Use os.tmpdir() for cross-platform compatibility (Windows + Unix)
      const normalizedPath = path.resolve(filePath);
      const tmpDir = path.resolve(os.tmpdir());

      // On Windows, paths are case-insensitive. We normalize both to check containment safely.
      const isWindows = process.platform === 'win32';
      const p = isWindows ? normalizedPath.toLowerCase() : normalizedPath;
      const t = isWindows ? tmpDir.toLowerCase() : tmpDir;

      if (!p.startsWith(t + path.sep) && p !== t) {
        console.error(`Cleanup service: Security violation - attempted to delete file outside temp directory: ${filePath}`);
        return;
      }

      // Check if file exists before attempting deletion
      try {
        await fs.access(filePath);
      } catch (accessError) {
        // File doesn't exist, which is fine - cleanup goal achieved
        console.log(`Cleanup service: File already deleted or doesn't exist: ${filePath}`);
        return;
      }

      // Attempt to delete the file
      await fs.unlink(filePath);
      console.log(`Cleanup service: Successfully deleted file: ${filePath}`);

    } catch (deleteError) {
      // Error-resilient deletion: log error but don't fail overall operation (Requirement 5.4)
      console.error(`Cleanup service: Failed to delete file ${filePath}:`, deleteError.message);

      // Don't throw the error - just log it and continue with other files
      // This ensures that one failed deletion doesn't prevent cleanup of other files
    }
  });

  // Wait for all deletion attempts to complete
  // Using Promise.allSettled to ensure all deletions are attempted even if some fail
  const results = await Promise.allSettled(deletePromises);

  // Log summary of cleanup operation
  const successful = results.filter(result => result.status === 'fulfilled').length;
  const failed = results.filter(result => result.status === 'rejected').length;

  console.log(`Cleanup service: Cleanup completed. Processed ${validPaths.length} files. Success: ${successful}, Errors: ${failed}`);
};

/**
 * Delete files with timeout to ensure cleanup doesn't hang
 * @param {string[]} filePaths - Array of file paths to delete
 * @param {number} timeoutMs - Timeout in milliseconds (default: 5000)
 * @returns {Promise<void>}
 */
const deleteFilesWithTimeout = async (filePaths, timeoutMs = 5000) => {
  const timeoutPromise = new Promise((_, reject) => {
    setTimeout(() => {
      reject(new Error(`Cleanup timeout after ${timeoutMs}ms`));
    }, timeoutMs);
  });

  try {
    await Promise.race([
      deleteFiles(filePaths),
      timeoutPromise
    ]);
  } catch (error) {
    if (error.message.includes('Cleanup timeout')) {
      console.error('Cleanup service: Timeout during file deletion, some files may not be cleaned up');
      // Don't throw - cleanup should be resilient
    } else {
      console.error('Cleanup service: Unexpected error during cleanup:', error.message);
    }
  }
};

module.exports = {
  deleteFiles,
  deleteFilesWithTimeout
};
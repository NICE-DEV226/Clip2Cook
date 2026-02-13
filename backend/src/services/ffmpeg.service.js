const ffmpeg = require('fluent-ffmpeg');
const ffmpegStatic = require('ffmpeg-static');
const { v4: uuidv4 } = require('uuid');
const path = require('path');
const fs = require('fs').promises;
const os = require('os');

// Configure FFmpeg path (per spectech.md section 3)
ffmpeg.setFfmpegPath(ffmpegStatic);

/**
 * FFmpeg Service for audio extraction from video files
 * Implements requirements 2.1, 2.2, 2.3, 2.5
 */

/**
 * Extract audio from video file in WAV format (mono, 16kHz)
 * @param {string} videoPath - Path to the input video file
 * @returns {Promise<string>} - Path to the extracted audio file
 * @throws {Error} - With code 'AUDIO_EXTRACTION_FAILED' if extraction fails
 */
const extractAudio = async (videoPath) => {
  // Validate input parameters (Requirement 2.3)
  if (!videoPath || typeof videoPath !== 'string') {
    const error = new Error('Invalid video path provided');
    error.code = 'AUDIO_EXTRACTION_FAILED';
    throw error;
  }

  // Generate unique filename for audio output (Requirement 2.5)
  // Use os.tmpdir() for cross-platform compatibility (Windows + Unix)
  const audioFilename = `clip2cook_${uuidv4()}_audio.wav`;
  const audioPath = path.join(os.tmpdir(), audioFilename);

  return new Promise((resolve, reject) => {
    // Configure FFmpeg for optimal Gemini processing (Requirements 2.1, 2.2)
    ffmpeg(videoPath)
      .audioCodec('pcm_s16le')  // 16-bit PCM
      .audioChannels(1)         // Mono channel
      .audioFrequency(16000)    // 16kHz frequency
      .format('wav')            // WAV format
      .on('end', async () => {
        try {
          // Verify file was created and check size (Requirement 2.4)
          const stats = await fs.stat(audioPath);
          const fileSizeMB = stats.size / (1024 * 1024);

          if (fileSizeMB > 20) {
            // Clean up oversized file
            try {
              await fs.unlink(audioPath);
            } catch (cleanupError) {
              // Log but don't fail on cleanup error
              console.error('Failed to cleanup oversized audio file:', cleanupError);
            }

            const error = new Error('Extracted audio file exceeds 20MB limit');
            error.code = 'AUDIO_EXTRACTION_FAILED';
            reject(error);
            return;
          }

          resolve(audioPath);
        } catch (statError) {
          const error = new Error(`Failed to verify extracted audio file: ${statError.message}`);
          error.code = 'AUDIO_EXTRACTION_FAILED';
          reject(error);
        }
      })
      .on('error', (err) => {
        // Handle corrupted video files and other FFmpeg errors (Requirement 2.3)
        const error = new Error(`Audio extraction failed: ${err.message}`);
        error.code = 'AUDIO_EXTRACTION_FAILED';
        reject(error);
      })
      .save(audioPath);
  });
};

module.exports = {
  extractAudio
};
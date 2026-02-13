const path = require('path');
const fs = require('fs');

// Smart path resolution: works in both Docker and local dev
// Docker layout:    /app/src/services/ + /app/videoDownloader/     → 2 levels up
// Local dev layout: backkk/backend/src/services/ + backkk/videoDownloader/ → 3 levels up  
const dockerPath = path.resolve(__dirname, '..', '..', 'videoDownloader');
const localPath = path.resolve(__dirname, '..', '..', '..', 'videoDownloader');
const videoDownloaderPath = fs.existsSync(dockerPath) ? dockerPath : localPath;
const { downloadVideo } = require(videoDownloaderPath);
const { extractAudio } = require('./ffmpeg.service');
const { analyzeText, transcribeAudio } = require('./groq.service'); // Consolidated Groq Service
const { validateRecipe, validateUrl, validateLanguage } = require('../utils/validator');
const { deleteFiles } = require('./cleanup.service');
const cache = require('./cache.service'); // NEW: Cache Service
const pLimit = require('p-limit');     // NEW: Concurrency Control
const { v4: uuidv4 } = require('uuid');
const os = require('os');

// Initialize concurrency limiter (Limit to 2 simultaneous analyses)
const limit = pLimit(2);

/**
 * Processing context to track created files for cleanup
 */
class ProcessingContext {
  constructor() {
    this.videoPath = null;
    this.audioPath = null;
    this.startTime = Date.now();
    this.filesToCleanup = [];
  }

  addFile(filePath) {
    if (filePath && !this.filesToCleanup.includes(filePath)) {
      this.filesToCleanup.push(filePath);
    }
  }

  getElapsedTime() {
    return Date.now() - this.startTime;
  }
}

/**
 * Main orchestrator function that coordinates the entire hybrid video analysis pipeline
 * Now with Caching and Concurrency Control
 */
const analyzeVideo = async (videoUrl, language = 'en') => {
  try {
    if (!validateUrl(videoUrl)) {
      const error = new Error('Invalid or unsupported video URL.');
      error.code = 'INVALID_URL';
      throw error;
    }

    if (!validateLanguage(language)) {
      const error = new Error('Invalid language parameter.');
      error.code = 'INVALID_URL';
      throw error;
    }

    // PILLAR 1: Check Cache (Instant result if already analyzed)
    const cachedResult = await cache.get(videoUrl, language);
    if (cachedResult) {
      return cachedResult;
    }

    // PILLAR 2: Concurrency Control (Queue the request if more than 2 are running)
    // This protects the CPU from being overwhelmed by multiple FFmpeg/AI tasks
    return await limit(async () => {
      const context = new ProcessingContext();
      let timeoutId = null;

      try {
        // Set up global timeout (300s)
        const GLOBAL_TIMEOUT_MS = parseInt(process.env.TIMEOUT_GLOBAL) || 300000;
        const timeoutPromise = new Promise((_, reject) => {
          timeoutId = setTimeout(() => {
            const error = new Error(`Processing timeout exceeded ${GLOBAL_TIMEOUT_MS / 1000} seconds`);
            error.code = 'TIMEOUT';
            reject(error);
          }, GLOBAL_TIMEOUT_MS);
        });

        const pipelinePromise = executePipeline(context, videoUrl, language);
        const result = await Promise.race([pipelinePromise, timeoutPromise]);

        if (timeoutId) clearTimeout(timeoutId);

        // Store in cache for future users
        await cache.set(videoUrl, language, result);

        return result;

      } catch (error) {
        if (timeoutId) clearTimeout(timeoutId);
        console.error('Pipeline error:', error.message);
        throw error;
      } finally {
        if (context.filesToCleanup.length > 0) {
          await deleteFiles(context.filesToCleanup).catch(err => console.error('Cleanup error:', err.message));
        }
      }
    });

  } catch (error) {
    throw error;
  }
};

/**
 * Execute the hybrid pipeline: Download -> Audio -> Groq (Transcribe) -> Gemini (Analyze)
 */
const executePipeline = async (context, videoUrl, language) => {
  // 1. Download Video
  const videoFilename = `clip2cook_${uuidv4()}.mp4`;
  context.videoPath = path.join(os.tmpdir(), videoFilename);
  console.log('Step 1: Downloading video...');
  await downloadVideo(videoUrl, context.videoPath);
  context.addFile(context.videoPath);

  // 2. Extract Audio
  console.log('Step 2: Normalizing/Extracting audio...');
  context.audioPath = await extractAudio(context.videoPath);
  context.addFile(context.audioPath);

  // 3. Transcribe with Groq (Whisper)
  console.log('Step 3: Transcribing with Groq Whisper...');
  const transcription = await transcribeAudio(context.audioPath);

  // 4. Analyze Text with Groq LLM
  console.log('Step 4: Analyzing text with Groq LLM...');
  const recipeData = await analyzeText(transcription, language);

  // 5. Validate Recipe
  if (!validateRecipe(recipeData)) {
    const error = new Error('Invalid recipe data structure');
    error.code = 'INVALID_JSON';
    throw error;
  }

  console.log(`Pipeline success in ${context.getElapsedTime()}ms`);
  return recipeData;
};

module.exports = {
  analyzeVideo
};

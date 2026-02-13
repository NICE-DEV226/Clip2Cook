const fs = require('fs');
const ytdl = require('@distube/ytdl-core');

/**
 * Downloads a YouTube video or audio to the specified output path using @distube/ytdl-core.
 * @param {string} url - The YouTube video URL.
 * @param {string} outputPath - The path to save the file.
 * @param {object} options - Options.
 */
async function downloadYouTube(url, outputPath, options = {}) {
    try {
        console.log(`Starting YouTube download via @distube/ytdl-core: ${url}`);

        // Get video info to find formats
        const info = await ytdl.getInfo(url);

        // Filter for audio/video combined or best audio+video
        // For Clip2Cook, we need audio, so just audio is fine? 
        // Spectech says: "Extract audio (FFmpeg)". If we download video, we extract audio later.
        // It's safer to download video with audio, or just audio if we only need audio.
        // But the pipeline expects a "videoPath". If we download audio only, ffmpeg extraction might fail if it expects video container?
        // Actually ffmpeg works on audio files too.
        // But to be safe and consistent with "videoDownloader", let's try to get video with audio.
        // 'lowest' quality video with audio is best for speed.

        const format = ytdl.chooseFormat(info.formats, { quality: 'lowest', filter: 'audioandvideo' });

        if (!format) {
            throw new Error('No suitable format found');
        }

        console.log(`Downloading format: ${format.qualityLabel} (${format.container})`);

        const stream = ytdl(url, { format: format });
        const writer = fs.createWriteStream(outputPath);

        stream.pipe(writer);

        return new Promise((resolve, reject) => {
            writer.on('finish', () => resolve(outputPath));
            writer.on('error', (err) => {
                fs.unlink(outputPath, () => { }); // Clean up
                reject(err);
            });
            stream.on('error', (err) => {
                fs.unlink(outputPath, () => { }); // Clean up
                reject(err);
            });
        });

    } catch (error) {
        throw new Error(`YouTube download failed: ${error.message}`);
    }
}

module.exports = { downloadYouTube };

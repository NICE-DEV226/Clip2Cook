const { downloadYouTube } = require('./youtube');
const { downloadTikTok } = require('./tiktok');

/**
 * Detects the platform from the URL.
 * @param {string} url 
 * @returns {'youtube' | 'tiktok' | 'unknown'}
 */
function detectPlatform(url) {
    if (/youtube\.com|youtu\.be/.test(url)) return 'youtube';
    if (/tiktok\.com/.test(url)) return 'tiktok';
    return 'unknown';
}

/**
 * Downloads a video from YouTube or TikTok to the specified path.
 * @param {string} url - The URL of the video
 * @param {string} outputPath - The local path to save the file (e.g., './video.mp4')
 * @param {object} options - Optional settings
 * @param {boolean} options.audioOnly - If true, tries to download audio only
 * @returns {Promise<string>} - Resolves with outputPath on success
 */
async function downloadVideo(url, outputPath, options = {}) {
    const platform = detectPlatform(url);

    try {
        if (platform === 'youtube') {
            console.log(`Starting YouTube download: ${url}`);
            await downloadYouTube(url, outputPath, options);
        } else if (platform === 'tiktok') {
            console.log(`Starting TikTok download: ${url}`);
            await downloadTikTok(url, outputPath, options);
        } else {
            throw new Error('Platform not supported. Only YouTube and TikTok URLs are accepted.');
        }

        console.log(`Download completed: ${outputPath}`);
        return outputPath;

    } catch (error) {
        console.error(`Error downloading from ${platform}:`, error.message);
        throw error;
    }
}

module.exports = { downloadVideo };

// Example usage if run directly
if (require.main === module) {
    const args = process.argv.slice(2);
    if (args.length < 2) {
        console.log('Usage: node index.js <url> <outputPath> [audioOnly=true|false]');
        process.exit(1);
    }
    const [url, output, audio] = args;
    downloadVideo(url, output, { audioOnly: audio === 'true' })
        .catch(err => process.exit(1));
}

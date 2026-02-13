const axios = require('axios');
const fs = require('fs');

/**
 * Downloads a TikTok video or audio to the specified output path.
 * Uses the public API from lovetik.com (alternative to tikwm).
 * @param {string} url - The TikTok video URL.
 * @param {string} outputPath - The path to save the file.
 * @param {object} options - Options (e.g., audioOnly).
 */
async function downloadTikTok(url, outputPath, options = {}) {
    // lovetik.com Public API endpoint
    const endpoint = 'https://lovetik.com/api/ajax/search';

    // Clean URL just in case
    const cleanUrl = url.split('?')[0];

    try {
        const res = await axios.post(
            endpoint,
            new URLSearchParams({ query: cleanUrl }),
            {
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
                    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
                    'X-Requested-With': 'XMLHttpRequest'
                },
                timeout: 15000
            }
        );

        const data = res.data;
        // console.log('API Response:', JSON.stringify(data).substring(0, 200) + '...'); 

        if (!data || data.status !== 'ok') {
            throw new Error(`TikTok API error: ${data.mess || 'Unknown error. Check URL.'}`);
        }

        let downloadUrl = null;

        if (options.audioOnly) {
            // LoveTik often provides MP3 in 'links'
            if (data.links) {
                const audioLink = data.links.find(l => l.t && l.t.toLowerCase().includes('audio') || l.f === 'mp3');
                if (audioLink) downloadUrl = audioLink.a;
            }
            if (!downloadUrl) throw new Error('No audio stream found for this TikTok.');
        } else {
            // Video: Prefer "No Watermark"
            if (data.links) {
                const noWatermark = data.links.find(l => l.t && (l.t.toLowerCase().includes('no watermark') || l.t.includes('Sans filigrane')));
                if (noWatermark) {
                    downloadUrl = noWatermark.a;
                } else {
                    // Fallback to first available
                    downloadUrl = data.links[0]?.a;
                }
            }
        }

        if (!downloadUrl) throw new Error('No download URL found in API response');

        // Download the file
        const writer = fs.createWriteStream(outputPath);
        const response = await axios({
            url: downloadUrl,
            method: 'GET',
            responseType: 'stream',
            headers: {
                'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
            }
        });

        response.data.pipe(writer);

        return new Promise((resolve, reject) => {
            writer.on('finish', () => resolve(outputPath));
            writer.on('error', (err) => {
                fs.unlink(outputPath, () => { }); // Clean up
                reject(err);
            });
        });

    } catch (error) {
        if (error.response) {
            throw new Error(`TikTok API HTTP failed: ${error.response.status}`);
        }
        // Propagate the exact error message for debugging
        throw new Error(`TikTok download failed: ${error.message}`);
    }
}

module.exports = { downloadTikTok };

const fs = require('fs').promises;
const path = require('path');
const crypto = require('crypto');
const os = require('os');

/**
 * Cache Service - Persistent file-based caching for recipe results
 * Ensures duplicate requests are resolved instantly and saves API costs.
 */

// Use a dedicated cache directory in the project or OS temp
const CACHE_DIR = path.join(process.cwd(), 'data', 'cache');

/**
 * Initialize cache directory
 */
const initCache = async () => {
    try {
        await fs.mkdir(CACHE_DIR, { recursive: true });
    } catch (err) {
        console.error('Failed to initialize cache directory:', err.message);
    }
};

/**
 * Generate a unique cache key from URL and language
 */
const generateKey = (url, language) => {
    // Normalize URL to prevent minor variations from missing the cache
    const normalizedUrl = url.trim().toLowerCase();
    return crypto.createHash('md5').update(`${normalizedUrl}_${language}`).digest('hex');
};

/**
 * Get item from cache
 * @param {string} url 
 * @param {string} language 
 * @returns {Promise<Object|null>}
 */
const get = async (url, language) => {
    const key = generateKey(url, language);
    const filePath = path.join(CACHE_DIR, `${key}.json`);

    try {
        const data = await fs.readFile(filePath, 'utf8');
        console.log(`Cache HIT for: ${url} (${language})`);
        return JSON.parse(data);
    } catch (err) {
        // Cache miss or error
        return null;
    }
};

/**
 * Store item in cache
 * @param {string} url 
 * @param {string} language 
 * @param {Object} data 
 */
const set = async (url, language, data) => {
    const key = generateKey(url, language);
    const filePath = path.join(CACHE_DIR, `${key}.json`);

    try {
        await initCache(); // Ensure dir exists
        await fs.writeFile(filePath, JSON.stringify(data, null, 2), 'utf8');
        console.log(`Cache STORED for: ${url} (${language})`);
    } catch (err) {
        console.error('Cache save failed:', err.message);
    }
};

module.exports = {
    get,
    set
};

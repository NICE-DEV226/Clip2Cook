const fs = require('fs').promises;
const path = require('path');

const ANNOUNCEMENT_PATH = path.join(__dirname, '../../data/announcements.json');

/**
 * Announcement Service
 * Manages global messages from Admin for the Flutter App.
 */

const initDb = async () => {
    try {
        const dir = path.dirname(ANNOUNCEMENT_PATH);
        await fs.mkdir(dir, { recursive: true });

        try {
            await fs.access(ANNOUNCEMENT_PATH);
        } catch {
            await fs.writeFile(ANNOUNCEMENT_PATH, JSON.stringify({ message: "", updatedAt: null }, null, 2));
        }
    } catch (error) { }
};

const getAnnouncement = async () => {
    await initDb();
    const data = await fs.readFile(ANNOUNCEMENT_PATH, 'utf8');
    return JSON.parse(data);
};

const setAnnouncement = async (message) => {
    await initDb();
    const data = {
        message: message || "",
        updatedAt: new Date().toISOString()
    };
    await fs.writeFile(ANNOUNCEMENT_PATH, JSON.stringify(data, null, 2));
    return data;
};

module.exports = {
    getAnnouncement,
    setAnnouncement
};

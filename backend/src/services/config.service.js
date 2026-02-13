const fs = require('fs').promises;
const path = require('path');

const CONFIG_PATH = path.join(__dirname, '../../data/config.json');

/**
 * Dynamic Config Service (Senior Level)
 * Allows platform management without code redeployment.
 */

const DEFAULT_CONFIG = {
    freeAnalysisLimit: 3,
    minAppVersion: "1.0.0",
    maintenanceMode: false,
    maintenanceMessage: "Le serveur est en maintenance. Nous revenons très vite !"
};

const initDb = async () => {
    try {
        const dir = path.dirname(CONFIG_PATH);
        await fs.mkdir(dir, { recursive: true });

        try {
            await fs.access(CONFIG_PATH);
        } catch {
            await fs.writeFile(CONFIG_PATH, JSON.stringify(DEFAULT_CONFIG, null, 2));
        }
    } catch (error) { }
};

const getConfig = async () => {
    await initDb();
    try {
        const data = await fs.readFile(CONFIG_PATH, 'utf8');
        return JSON.parse(data);
    } catch (error) {
        return DEFAULT_CONFIG;
    }
};

const updateConfig = async (newConfig) => {
    await initDb();
    const currentConfig = await getConfig();
    const updatedConfig = { ...currentConfig, ...newConfig };
    await fs.writeFile(CONFIG_PATH, JSON.stringify(updatedConfig, null, 2));
    return updatedConfig;
};

module.exports = {
    getConfig,
    updateConfig,
    DEFAULT_CONFIG
};

const BACKEND_URL = process.env.NEXT_PUBLIC_BACKEND_URL;

export interface User {
    userId: string;
    tier: 'FREE' | 'PRO';
    usage: number;
    createdAt: string;
    lastUsedAt?: string;
    updatedAt?: string;
}

export interface CacheStats {
    itemCount: number;
    totalSizeBytes: number;
    totalSizeMB: string;
    systemDiskUsage?: number;
}

export interface Announcement {
    message: string;
    updatedAt: string | null;
}

export interface PlatformEvent {
    id: string;
    type: 'QUOTA_REACHED' | 'TIER_UPGRADED' | 'NEW_USER';
    userId: string;
    metadata: any;
    timestamp: string;
}

export interface GlobalConfig {
    freeAnalysisLimit: number;
    minAppVersion: string;
    maintenanceMode: boolean;
    maintenanceMessage: string;
}

/**
 * Standard API Client for Admin operations
 */
export const adminApi = {
    // Helper for requests
    async request<T>(endpoint: string, options: RequestInit = {}): Promise<T> {
        const url = `${BACKEND_URL}${endpoint}`;
        const headers = {
            'Content-Type': 'application/json',
            'x-admin-key': 'Admin_Master_Key_Clip2Cook_777',
            ...options.headers,
        };

        const response = await fetch(url, { ...options, headers });
        const data = await response.json();

        if (!response.ok) {
            throw new Error(data.message || 'API Request failed');
        }

        return data;
    },

    // USERS
    async getUsers(): Promise<{ success: boolean; users: User[] }> {
        return this.request('/admin/users');
    },

    async updateUserTier(userId: string, tier: 'FREE' | 'PRO'): Promise<{ success: boolean; user: User }> {
        return this.request('/admin/users/tier', {
            method: 'POST',
            body: JSON.stringify({ userId, tier }),
        });
    },

    async resetUserUsage(userId: string): Promise<{ success: boolean; user: User }> {
        return this.request('/admin/users/reset', {
            method: 'POST',
            body: JSON.stringify({ userId }),
        });
    },

    // CACHE
    async getCacheStats(): Promise<{ success: boolean; stats: CacheStats }> {
        return this.request('/admin/cache');
    },

    async clearCache(): Promise<{ success: boolean; message: string }> {
        return this.request('/admin/cache/clear', { method: 'POST' });
    },

    // ANNOUNCEMENTS
    async getAnnouncement(): Promise<Announcement> {
        return this.request('/announcement');
    },

    async updateAnnouncement(message: string): Promise<{ success: boolean; result: Announcement }> {
        return this.request('/admin/announcement', {
            method: 'POST',
            body: JSON.stringify({ message }),
        });
    },

    // GLOBAL CONFIG [NEW]
    async getGlobalConfig(): Promise<{ success: boolean; config: GlobalConfig }> {
        return this.request('/admin/config');
    },

    async updateGlobalConfig(config: Partial<GlobalConfig>): Promise<{ success: boolean; config: GlobalConfig }> {
        return this.request('/admin/config', {
            method: 'POST',
            body: JSON.stringify(config),
        });
    },

    // LIVE ACTIVITY & INTELLIGENCE
    async getEvents(limit = 50): Promise<{ success: boolean; events: PlatformEvent[] }> {
        return this.request(`/admin/events?limit=${limit}`);
    },

    async getUser(userId: string): Promise<{ success: boolean; user: User }> {
        return this.request(`/admin/users/${userId}`);
    },
};

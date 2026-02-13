'use client';

import { useEffect, useState } from 'react';
import { adminApi, PlatformEvent } from '@/lib/api';
import { useNotifications } from '@/context/NotificationContext';
import {
    Zap,
    ArrowUpCircle,
    UserPlus,
    AlertCircle,
    Clock,
    RefreshCw,
    Loader2,
    Trash2
} from 'lucide-react';

export default function ActivityPage() {
    const [events, setEvents] = useState<PlatformEvent[]>([]);
    const [loading, setLoading] = useState(true);
    const { showToast } = useNotifications();

    useEffect(() => {
        fetchEvents();
        // Poll for new events every 30 seconds
        const interval = setInterval(fetchEvents, 30000);
        return () => clearInterval(interval);
    }, []);

    const fetchEvents = async () => {
        try {
            const res = await adminApi.getEvents(50);
            setEvents(res.events);
        } catch (error) {
            console.error('Failed to fetch events', error);
            showToast('Erreur lors du chargement de l\'activité.', 'error');
        } finally {
            setLoading(false);
        }
    };

    if (loading) {
        return (
            <div className="flex items-center justify-center h-[60vh]">
                <Loader2 className="animate-spin text-orange-500 w-12 h-12" />
            </div>
        );
    }

    return (
        <div className="space-y-8">
            <div className="flex justify-between items-end">
                <div>
                    <h1 className="text-3xl font-bold tracking-tight">Live Platform Activity</h1>
                    <p className="text-slate-400 mt-1">Real-time business and system events logs.</p>
                </div>
                <button
                    onClick={() => fetchEvents()}
                    className="p-2 hover:bg-slate-800 rounded-xl transition-all text-slate-500 hover:text-white flex items-center gap-2 text-sm font-bold"
                >
                    <RefreshCw size={18} />
                    Refresh Feed
                </button>
            </div>

            <div className="glass rounded-3xl overflow-hidden border border-slate-800/50">
                <div className="p-6 border-b border-slate-800 bg-slate-900/30 flex items-center justify-between">
                    <h2 className="text-sm font-bold text-slate-500 uppercase tracking-widest flex items-center gap-2">
                        <Clock size={16} />
                        Recent Events Log
                    </h2>
                    <div className="px-3 py-1 bg-green-500/10 text-green-500 rounded-full text-[10px] font-bold animate-pulse">
                        LIVE TRACKING ACTIVE
                    </div>
                </div>

                <div className="divide-y divide-slate-800/50">
                    {events.length === 0 ? (
                        <div className="p-20 text-center text-slate-500">
                            <Clock className="mx-auto mb-4 opacity-20" size={48} />
                            <p>No activity recorded yet.</p>
                        </div>
                    ) : (
                        events.map((event) => (
                            <EventRow key={event.id} event={event} />
                        ))
                    )}
                </div>
            </div>
        </div>
    );
}

function EventRow({ event }: { event: PlatformEvent }) {
    const isQuota = event.type === 'QUOTA_REACHED';
    const isUpgrade = event.type === 'TIER_UPGRADED';
    const isNew = event.type === 'NEW_USER';

    return (
        <div className="p-6 flex items-start gap-5 hover:bg-slate-800/30 transition-colors group">
            <div className={`p-3 rounded-2xl shadow-lg border ${isQuota ? 'bg-red-500/10 text-red-500 border-red-500/10' :
                    isUpgrade ? 'bg-orange-500/10 text-orange-500 border-orange-500/10' :
                        'bg-blue-500/10 text-blue-500 border-blue-500/10'
                }`}>
                {isQuota ? <AlertCircle size={24} /> :
                    isUpgrade ? <ArrowUpCircle size={24} /> :
                        <UserPlus size={24} />}
            </div>

            <div className="flex-1">
                <div className="flex items-center justify-between">
                    <h3 className="font-bold text-slate-200">
                        {isQuota ? 'Quota Depleted' :
                            isUpgrade ? 'Tier Upgraded' :
                                'New User Joined'}
                    </h3>
                    <span className="text-xs text-slate-500 font-mono">
                        {new Date(event.timestamp).toLocaleString()}
                    </span>
                </div>
                <p className="text-sm text-slate-400 mt-1">
                    User <span className="text-slate-200 font-mono text-xs bg-slate-800 px-1.5 py-0.5 rounded">{event.userId}</span> {
                        isQuota ? `reached their free limit of ${event.metadata.limit} analyses.` :
                            isUpgrade ? `has been upgraded from ${event.metadata.from} to ${event.metadata.to}.` :
                                `just registered on the platform.`
                    }
                </p>
            </div>

            <div className="opacity-0 group-hover:opacity-100 transition-opacity">
                <button className="p-2 text-slate-600 hover:text-white transition-colors">
                    <Zap size={18} />
                </button>
            </div>
        </div>
    );
}

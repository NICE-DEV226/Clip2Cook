'use client';

import { useEffect, useState } from 'react';
import { adminApi, CacheStats } from '@/lib/api';
import { useNotifications } from '@/context/NotificationContext';
import {
    Database,
    Trash2,
    Loader2,
    HardDrive,
    FileJson,
    AlertTriangle
} from 'lucide-react';

export default function CachePage() {
    const [stats, setStats] = useState<CacheStats | null>(null);
    const [loading, setLoading] = useState(true);
    const [clearing, setClearing] = useState(false);
    const { showToast, showConfirm } = useNotifications();

    useEffect(() => {
        fetchData();
    }, []);

    const fetchData = async () => {
        try {
            const res = await adminApi.getCacheStats();
            setStats(res.stats);
        } catch (error) {
            console.error('Failed to fetch cache stats', error);
            showToast('Impossible de récupérer les stats du cache.', 'error');
        } finally {
            setLoading(false);
        }
    };

    const handleClear = () => {
        showConfirm({
            title: 'Vider le cache ?',
            message: 'Cette action supprimera toutes les recettes analysées. L\'IA devra tout recalculer, ce qui augmentera tes coûts d\'API.',
            confirmLabel: 'Vider tout le cache',
            type: 'danger',
            onConfirm: async () => {
                setClearing(true);
                try {
                    await adminApi.clearCache();
                    showToast('Le cache a été vidé avec succès !');
                    await fetchData();
                } catch (error) {
                    showToast('Erreur lors du nettoyage du cache.', 'error');
                } finally {
                    setClearing(false);
                }
            }
        });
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
            <div>
                <h1 className="text-3xl font-bold tracking-tight">Cache & Storage</h1>
                <p className="text-slate-400 mt-1">Monitor and optimize local file storage on the VPS.</p>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
                {/* Local App Cache */}
                <div className="glass p-8 rounded-2xl space-y-4">
                    <div className="bg-orange-500/10 p-3 rounded-xl w-fit">
                        <HardDrive className="text-orange-500" size={32} />
                    </div>
                    <div>
                        <p className="text-slate-400 font-medium tracking-tight">App Cache (Local)</p>
                        <p className="text-4xl font-bold mt-1 text-white">{stats?.totalSizeMB || '0'} <span className="text-xl text-slate-500">MB</span></p>
                    </div>
                    <p className="text-xs text-slate-500 uppercase tracking-widest font-bold">Files in data/cache</p>
                </div>

                {/* Stored Recipe Count */}
                <div className="glass p-8 rounded-2xl space-y-4">
                    <div className="bg-blue-500/10 p-3 rounded-xl w-fit">
                        <FileJson className="text-blue-500" size={32} />
                    </div>
                    <div>
                        <p className="text-slate-400 font-medium tracking-tight">Cached Recipes</p>
                        <p className="text-4xl font-bold mt-1 text-white">{stats?.itemCount || 0}</p>
                    </div>
                    <p className="text-slate-500 text-sm">Optimized JSON metadata.</p>
                </div>

                {/* Real VPS System Storage */}
                <div className={`glass p-8 rounded-2xl space-y-4 border-2 transition-all ${(stats?.systemDiskUsage || 0) > 85 ? 'border-red-500/30' : 'border-transparent'
                    }`}>
                    <div className={`p-3 rounded-xl w-fit ${(stats?.systemDiskUsage || 0) > 85 ? 'bg-red-500/10' : 'bg-emerald-500/10'
                        }`}>
                        <Database className={(stats?.systemDiskUsage || 0) > 85 ? 'text-red-500' : 'text-emerald-500'} size={32} />
                    </div>
                    <div>
                        <p className="text-slate-400 font-medium tracking-tight uppercase">VPS System Storage</p>
                        <p className="text-4xl font-bold mt-1 text-white">{stats?.systemDiskUsage || 0} <span className="text-xl text-slate-500">%</span></p>
                    </div>
                    <div className="w-full bg-slate-800 h-2 rounded-full overflow-hidden">
                        <div
                            className={`h-full transition-all duration-1000 ${(stats?.systemDiskUsage || 0) > 85 ? 'bg-red-500' : 'bg-emerald-500'
                                }`}
                            style={{ width: `${stats?.systemDiskUsage || 0}%` }}
                        />
                    </div>
                    <p className="text-[10px] text-slate-500 uppercase tracking-widest font-bold">Real-time VPS Disk Load</p>
                </div>
            </div>

            <section className="bg-red-500/5 border border-red-500/20 rounded-2xl p-8 flex flex-col md:flex-row items-center justify-between gap-6">
                <div className="flex items-center gap-4">
                    <div className="bg-red-500/20 p-4 rounded-full">
                        <AlertTriangle className="text-red-500" size={32} />
                    </div>
                    <div>
                        <h3 className="text-xl font-bold text-red-100">Danger Zone</h3>
                        <p className="text-red-200/60 mt-0.5">Wiping the cache will force the AI to re-analyze every video, increasing costs.</p>
                    </div>
                </div>
                <button
                    onClick={handleClear}
                    disabled={clearing}
                    className="bg-red-500 hover:bg-red-600 disabled:opacity-50 text-white font-bold py-4 px-8 rounded-xl flex items-center gap-2 transition-all cursor-pointer whitespace-nowrap"
                >
                    <Trash2 size={20} />
                    {clearing ? 'Clearing...' : 'Wipe File Cache'}
                </button>
            </section>
        </div>
    );
}

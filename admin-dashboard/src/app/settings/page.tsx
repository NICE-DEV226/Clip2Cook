'use client';

import { useEffect, useState } from 'react';
import { adminApi, GlobalConfig } from '@/lib/api';
import { useNotifications } from '@/context/NotificationContext';
import {
    Settings as SettingsIcon,
    Terminal,
    ShieldAlert,
    Globe,
    Lock,
    Zap,
    CheckCircle2,
    AlertTriangle,
    Loader2,
    Save,
    Power
} from 'lucide-react';

export default function SettingsPage() {
    const [config, setConfig] = useState<GlobalConfig | null>(null);
    const [loading, setLoading] = useState(true);
    const [updating, setUpdating] = useState(false);
    const { showToast, showConfirm } = useNotifications();

    useEffect(() => {
        fetchConfig();
    }, []);

    const fetchConfig = async () => {
        try {
            const res = await adminApi.getGlobalConfig();
            setConfig(res.config);
        } catch (error) {
            console.error('Failed to fetch config', error);
            showToast('Erreur lors du chargement de la config.', 'error');
        } finally {
            setLoading(false);
        }
    };

    const handleUpdate = async (e: React.FormEvent<HTMLFormElement>) => {
        e.preventDefault();
        const formData = new FormData(e.currentTarget);
        const newConfig: Partial<GlobalConfig> = {
            freeAnalysisLimit: Number(formData.get('freeAnalysisLimit')),
            minAppVersion: formData.get('minAppVersion') as string,
            maintenanceMessage: formData.get('maintenanceMessage') as string,
        };

        setUpdating(true);
        try {
            await adminApi.updateGlobalConfig(newConfig);
            showToast('Configuration mise à jour avec succès !');
            await fetchConfig();
        } catch (error) {
            showToast('Erreur lors de la sauvegarde.', 'error');
        } finally {
            setUpdating(false);
        }
    };

    const toggleMaintenance = () => {
        if (!config) return;

        showConfirm({
            title: config.maintenanceMode ? 'Désactiver la maintenance ?' : 'Activer la maintenance ?',
            message: config.maintenanceMode
                ? 'L\'application sera de nouveau accessible pour tous les utilisateurs.'
                : 'ATTENTION : L\'application sera bloquée pour TOUS les utilisateurs sauf les admins.',
            confirmLabel: config.maintenanceMode ? 'Désactiver' : 'Activer Mode Maintenance',
            type: config.maintenanceMode ? 'info' : 'danger',
            onConfirm: async () => {
                setUpdating(true);
                try {
                    await adminApi.updateGlobalConfig({ maintenanceMode: !config.maintenanceMode });
                    showToast(config.maintenanceMode ? 'Maintenance désactivée !' : 'Mode Maintenance activé !');
                    await fetchConfig();
                } catch (error) {
                    showToast('Erreur lors du changement de statut.', 'error');
                } finally {
                    setUpdating(false);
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
            <div className="flex justify-between items-center">
                <div>
                    <h1 className="text-3xl font-bold tracking-tight">Platform Governance</h1>
                    <p className="text-slate-400 mt-1">Full control over quotas, versions, and system status.</p>
                </div>
                <div className="flex items-center gap-2 px-4 py-2 bg-slate-900 border border-slate-800 rounded-xl text-xs font-bold text-slate-500">
                    <div className="w-2 h-2 rounded-full bg-green-500 animate-pulse"></div>
                    CONNECTED TO API
                </div>
            </div>

            <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
                {/* Core Configuration */}
                <section className="lg:col-span-2 glass rounded-2xl p-8 space-y-8">
                    <div className="flex items-center gap-3">
                        <Terminal className="text-blue-500" size={24} />
                        <h2 className="text-xl font-bold text-white">Application Global Config</h2>
                    </div>

                    <form onSubmit={handleUpdate} className="grid grid-cols-1 md:grid-cols-2 gap-8">
                        <div className="space-y-4">
                            <div className="space-y-2">
                                <label className="text-xs font-bold text-slate-500 uppercase tracking-widest">Free User Quota (Limit)</label>
                                <input
                                    name="freeAnalysisLimit"
                                    type="number"
                                    defaultValue={config?.freeAnalysisLimit}
                                    className="w-full bg-slate-900 border border-slate-800 rounded-xl px-4 py-3 text-slate-200 outline-none focus:border-blue-500/50 transition-all font-mono"
                                />
                                <p className="text-[10px] text-slate-600">Nombre d'analyses offertes avant de bloquer l'utilisateur.</p>
                            </div>

                            <div className="space-y-2">
                                <label className="text-xs font-bold text-slate-500 uppercase tracking-widest">Min Supported App Version</label>
                                <input
                                    name="minAppVersion"
                                    type="text"
                                    defaultValue={config?.minAppVersion}
                                    placeholder="e.g. 1.1.0"
                                    className="w-full bg-slate-900 border border-slate-800 rounded-xl px-4 py-3 text-slate-200 outline-none focus:border-blue-500/50 transition-all font-mono"
                                />
                                <p className="text-[10px] text-slate-600">Les versions plus anciennes recevront une alerte de mise à jour.</p>
                            </div>
                        </div>

                        <div className="space-y-2">
                            <label className="text-xs font-bold text-slate-500 uppercase tracking-widest">Maintenance Message</label>
                            <textarea
                                name="maintenanceMessage"
                                rows={4}
                                defaultValue={config?.maintenanceMessage}
                                className="w-full bg-slate-900 border border-slate-800 rounded-xl px-4 py-3 text-slate-200 outline-none focus:border-blue-500/50 transition-all font-medium resize-none"
                            />
                            <p className="text-[10px] text-slate-600">Message affiché aux utilisateurs pendant la maintenance.</p>
                            <div className="flex justify-end pt-4">
                                <button
                                    type="submit"
                                    disabled={updating}
                                    className="bg-blue-600 hover:bg-blue-700 disabled:opacity-50 text-white font-bold py-3 px-8 rounded-xl flex items-center gap-2 transition-all cursor-pointer shadow-lg shadow-blue-500/20"
                                >
                                    <Save size={18} />
                                    {updating ? 'Saving...' : 'Save Settings'}
                                </button>
                            </div>
                        </div>
                    </form>
                </section>

                {/* Maintenance Switch */}
                <section className={`glass rounded-2xl p-8 border-2 transition-all ${config?.maintenanceMode ? 'border-orange-500/50 bg-orange-500/5' : 'border-emerald-500/20'
                    }`}>
                    <div className="flex items-center justify-between mb-6">
                        <div className="flex items-center gap-3">
                            <div className={`p-2 rounded-lg ${config?.maintenanceMode ? 'bg-orange-500/20 text-orange-500' : 'bg-emerald-500/20 text-emerald-500'}`}>
                                <Power size={24} />
                            </div>
                            <h2 className="text-xl font-bold">Maintenance Mode</h2>
                        </div>
                        <button
                            onClick={toggleMaintenance}
                            disabled={updating}
                            className={`px-6 py-2 rounded-full font-bold text-xs uppercase tracking-widest transition-all ${config?.maintenanceMode
                                    ? 'bg-orange-500 text-white shadow-lg shadow-orange-500/40'
                                    : 'bg-slate-800 text-slate-400 hover:bg-slate-700'
                                }`}
                        >
                            {config?.maintenanceMode ? 'DÉSACTIVER' : 'ACTIVER'}
                        </button>
                    </div>

                    <div className="flex items-start gap-4 p-4 bg-slate-900 rounded-xl border border-slate-800">
                        <AlertTriangle className={config?.maintenanceMode ? 'text-orange-500' : 'text-slate-500'} size={24} />
                        <p className="text-sm text-slate-400 leading-relaxed">
                            {config?.maintenanceMode
                                ? "Le mode maintenance est ACTIF. Toutes les analyses sont bloquées pour les utilisateurs."
                                : "Le mode maintenance est inactif. L'application fonctionne normalement."}
                        </p>
                    </div>
                </section>

                {/* Security Summary */}
                <section className="glass rounded-2xl p-8 space-y-6">
                    <div className="flex items-center gap-3">
                        <ShieldAlert className="text-green-500" size={24} />
                        <h2 className="text-xl font-bold text-white">System Integrity</h2>
                    </div>

                    <div className="space-y-4">
                        <div className="flex items-center justify-between p-4 bg-slate-900/50 rounded-xl border border-slate-800">
                            <div className="flex items-center gap-3">
                                <Lock size={18} className="text-slate-400" />
                                <span className="text-sm font-medium">Admin Master Access</span>
                            </div>
                            <span className="text-[10px] bg-green-500/10 text-green-500 px-2 py-1 rounded font-bold uppercase">Authenticated</span>
                        </div>
                        <div className="flex items-center justify-between p-4 bg-slate-900/50 rounded-xl border border-slate-800">
                            <div className="flex items-center gap-3">
                                <Globe size={18} className="text-slate-400" />
                                <span className="text-sm font-medium">Gateway Protocol</span>
                            </div>
                            <span className="text-[10px] bg-blue-500/10 text-blue-500 px-2 py-1 rounded font-bold uppercase tracking-tight text-white">HTTPS/Fastify</span>
                        </div>
                    </div>
                </section>
            </div>
        </div>
    );
}

'use client';

import { useEffect, useState } from 'react';
import { adminApi, User } from '@/lib/api';
import { useNotifications } from '@/context/NotificationContext';
import {
    Users as UsersIcon,
    ShieldCheck,
    RotateCcw,
    Loader2,
    Search,
    Eye,
    X,
    Calendar,
    Zap,
    AlertCircle
} from 'lucide-react';

export default function UsersPage() {
    const [users, setUsers] = useState<User[]>([]);
    const [loading, setLoading] = useState(true);
    const [updating, setUpdating] = useState(false);
    const [search, setSearch] = useState('');
    const [tierFilter, setTierFilter] = useState<'ALL' | 'PRO' | 'FREE'>('ALL');
    const [selectedUserId, setSelectedUserId] = useState<string | null>(null);
    const { showToast, showConfirm } = useNotifications();

    useEffect(() => {
        fetchData();
    }, []);

    const fetchData = async () => {
        try {
            const usersRes = await adminApi.getUsers();
            setUsers(usersRes.users);
        } catch (error) {
            console.error('Failed to fetch users', error);
            showToast('Erreur lors du chargement des utilisateurs.', 'error');
        } finally {
            setLoading(false);
        }
    };

    // ... handle actions ...
    const toggleTier = (userId: string, currentTier: string) => {
        const newTier = currentTier === 'FREE' ? 'PRO' : 'FREE';
        showConfirm({
            title: `Changer le tier ?`,
            message: `Voulez-vous passer l'utilisateur ${userId} en mode ${newTier} ?`,
            confirmLabel: `Passer en ${newTier}`,
            onConfirm: async () => {
                setUpdating(true);
                try {
                    await adminApi.updateUserTier(userId, newTier);
                    showToast(`Utilisateur mis à jour en ${newTier} !`);
                    await fetchData();
                } catch (error) {
                    showToast('Erreur de mise à jour.', 'error');
                } finally {
                    setUpdating(false);
                }
            }
        });
    };

    const resetUsage = (userId: string) => {
        showConfirm({
            title: 'Réinitialiser les crédits ?',
            message: `L'utilisateur ${userId} pourra de nouveau effectuer des analyses gratuites.`,
            confirmLabel: 'Réinitialiser',
            type: 'info',
            onConfirm: async () => {
                setUpdating(true);
                try {
                    await adminApi.resetUserUsage(userId);
                    showToast('Crédits réinitialisés avec succès !');
                    await fetchData();
                } catch (error) {
                    showToast('Erreur lors de la réinitialisation.', 'error');
                } finally {
                    setUpdating(false);
                }
            }
        });
    };

    const filteredUsers = users.filter(u => {
        const matchesSearch = u.userId.toLowerCase().includes(search.toLowerCase());
        const matchesTier = tierFilter === 'ALL' || u.tier === tierFilter;
        return matchesSearch && matchesTier;
    });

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
                <h1 className="text-3xl font-bold tracking-tight">User Management</h1>
                <p className="text-slate-400 mt-1">Manage user tiers, quotas, and access levels.</p>
            </div>

            <div className="flex flex-col md:flex-row items-center gap-4">
                <div className="flex items-center gap-4 bg-slate-900/50 border border-slate-800 p-4 rounded-2xl flex-1 w-full">
                    <Search className="text-slate-500" size={20} />
                    <input
                        type="text"
                        placeholder="Search by User ID..."
                        className="bg-transparent border-none outline-none text-slate-200 w-full"
                        value={search}
                        onChange={(e) => setSearch(e.target.value)}
                    />
                </div>

                <div className="flex items-center gap-3 bg-slate-900/50 border border-slate-800 p-2 rounded-2xl w-full md:w-auto">
                    <button
                        onClick={() => setTierFilter('ALL')}
                        className={`px-4 py-2 rounded-xl text-xs font-bold transition-all ${tierFilter === 'ALL' ? 'bg-slate-800 text-white shadow-lg' : 'text-slate-500 hover:text-slate-300'}`}
                    >
                        ALL
                    </button>
                    <button
                        onClick={() => setTierFilter('PRO')}
                        className={`px-4 py-2 rounded-xl text-xs font-bold transition-all ${tierFilter === 'PRO' ? 'bg-orange-500/20 text-orange-500 shadow-lg shadow-orange-500/10' : 'text-slate-500 hover:text-slate-300'}`}
                    >
                        PRO
                    </button>
                    <button
                        onClick={() => setTierFilter('FREE')}
                        className={`px-4 py-2 rounded-xl text-xs font-bold transition-all ${tierFilter === 'FREE' ? 'bg-slate-700 text-white shadow-lg' : 'text-slate-500 hover:text-slate-300'}`}
                    >
                        FREE
                    </button>
                </div>
            </div>

            <section className="glass rounded-2xl overflow-hidden">
                <div className="overflow-x-auto">
                    <table className="w-full text-left">
                        <thead>
                            <tr className="bg-slate-900/50 text-slate-400 text-xs uppercase tracking-widest font-bold">
                                <th className="px-6 py-4">User Identity</th>
                                <th className="px-6 py-4">Tier</th>
                                <th className="px-6 py-4">Usage (Credits)</th>
                                <th className="px-6 py-4">Registration</th>
                                <th className="px-6 py-4 text-right">Actions</th>
                            </tr>
                        </thead>
                        <tbody className="divide-y divide-slate-800/50">
                            {filteredUsers.map((user) => (
                                <tr key={user.userId} className="hover:bg-slate-800/30 transition-colors">
                                    <td className="px-6 py-4 font-medium">{user.userId}</td>
                                    <td className="px-6 py-4">
                                        <span className={`px-2 py-1 rounded text-[10px] font-bold ${user.tier === 'PRO' ? 'bg-orange-500/20 text-orange-500' : 'bg-slate-700 text-slate-300'
                                            }`}>
                                            {user.tier}
                                        </span>
                                    </td>
                                    <td className="px-6 py-4">
                                        <div className="flex items-center gap-2">
                                            <span className="font-mono">{user.usage}</span>
                                            <span className="text-slate-500 text-sm">/ {user.tier === 'PRO' ? '∞' : '3'}</span>
                                        </div>
                                    </td>
                                    <td className="px-6 py-4 text-slate-400 text-sm">
                                        {new Date(user.createdAt).toLocaleDateString()}
                                    </td>
                                    <td className="px-6 py-4 text-right">
                                        <div className="flex items-center justify-end gap-2">
                                            <button
                                                onClick={() => setSelectedUserId(user.userId)}
                                                title="Inspect User"
                                                className="p-2 hover:bg-slate-800 hover:text-white rounded-lg transition-all"
                                            >
                                                <Eye size={18} />
                                            </button>
                                            <button
                                                onClick={() => toggleTier(user.userId, user.tier)}
                                                title="Change Tier"
                                                disabled={updating}
                                                className="p-2 hover:bg-orange-500/10 hover:text-orange-500 rounded-lg transition-all disabled:opacity-50"
                                            >
                                                <ShieldCheck size={18} />
                                            </button>
                                            <button
                                                onClick={() => resetUsage(user.userId)}
                                                title="Reset Usage"
                                                disabled={updating}
                                                className="p-2 hover:bg-blue-500/10 hover:text-blue-500 rounded-lg transition-all disabled:opacity-50"
                                            >
                                                <RotateCcw size={18} />
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                            ))}
                        </tbody>
                    </table>
                    {filteredUsers.length === 0 && (
                        <div className="p-20 text-center text-slate-500">
                            No users found.
                        </div>
                    )}
                </div>
            </section>

            {selectedUserId && (
                <UserDetailsDrawer
                    userId={selectedUserId}
                    onClose={() => setSelectedUserId(null)}
                />
            )}
        </div>
    );
}

function UserDetailsDrawer({ userId, onClose }: { userId: string, onClose: () => void }) {
    const [user, setUser] = useState<User | null>(null);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        const fetchDetails = async () => {
            try {
                const res = await adminApi.getUser(userId);
                setUser(res.user);
            } catch (error) {
                console.error('Failed to fetch user details', error);
            } finally {
                setLoading(false);
            }
        };
        fetchDetails();
    }, [userId]);

    return (
        <div className="fixed inset-y-0 right-0 w-full max-w-md bg-slate-900 border-l border-slate-800 shadow-[2xl] z-[120] animate-drawer" suppressHydrationWarning>
            <div className="flex items-center justify-between p-6 border-b border-slate-800">
                <h2 className="text-xl font-bold">User Intelligence</h2>
                <button onClick={onClose} className="p-2 hover:bg-slate-800 rounded-lg text-slate-500 transition-colors">
                    <X size={20} />
                </button>
            </div>

            <div className="p-8 space-y-8 overflow-y-auto h-[calc(100vh-80px)]">
                {loading ? (
                    <div className="flex items-center justify-center p-20">
                        <Loader2 className="animate-spin text-orange-500" />
                    </div>
                ) : user ? (
                    <>
                        <div className="text-center space-y-2">
                            <div className="w-20 h-20 bg-slate-800 rounded-3xl mx-auto flex items-center justify-center text-3xl font-bold text-orange-500 border border-orange-500/20 shadow-xl shadow-orange-500/5">
                                {user.userId.substring(0, 2).toUpperCase()}
                            </div>
                            <h3 className="text-2xl font-bold font-mono text-slate-200">{user.userId}</h3>
                            <span className={`inline-block px-3 py-1 rounded-full text-xs font-bold ${user.tier === 'PRO' ? 'bg-orange-500/20 text-orange-500' : 'bg-slate-700 text-slate-400'
                                }`}>
                                {user.tier} MEMBER
                            </span>
                        </div>

                        <div className="grid grid-cols-2 gap-4">
                            <div className="bg-slate-950/50 p-4 rounded-2xl border border-slate-800">
                                <p className="text-[10px] text-slate-500 uppercase font-bold tracking-widest mb-1">Total Usage</p>
                                <p className="text-2xl font-bold text-white">{user.usage}</p>
                            </div>
                            <div className="bg-slate-950/50 p-4 rounded-2xl border border-slate-800">
                                <p className="text-[10px] text-slate-500 uppercase font-bold tracking-widest mb-1">Credit Limit</p>
                                <p className="text-2xl font-bold text-white">{user.tier === 'PRO' ? '∞' : '3'}</p>
                            </div>
                        </div>

                        <div className="space-y-4">
                            <h4 className="text-xs font-bold text-slate-500 uppercase tracking-widest pl-1">Device & Session</h4>
                            <div className="space-y-2">
                                <DetailItem icon={<Calendar size={16} />} label="Registration" value={new Date(user.createdAt).toLocaleString()} />
                                <DetailItem icon={<Zap size={16} />} label="Last Activity" value={user.lastUsedAt ? new Date(user.lastUsedAt).toLocaleString() : 'Never'} />
                            </div>
                        </div>

                        <div className="bg-blue-500/5 border border-blue-500/10 p-6 rounded-2xl space-y-3">
                            <div className="flex items-center gap-2 text-blue-500 font-bold text-xs uppercase tracking-widest">
                                <AlertCircle size={14} />
                                <span>Risk Analysis</span>
                            </div>
                            <p className="text-sm text-blue-200/60 leading-relaxed">
                                This user is {user.usage > 2 ? 'approaching' : 'well within'} their threshold. {user.tier === 'FREE' ? 'Consider manual outreach for PRO upgrade.' : 'N/A'}
                            </p>
                        </div>
                    </>
                ) : (
                    <p className="text-center text-slate-500">User not found.</p>
                )}
            </div>
        </div>
    );
}

function DetailItem({ icon, label, value }: { icon: React.ReactNode, label: string, value: string }) {
    return (
        <div className="flex items-center justify-between p-4 bg-slate-950/30 rounded-xl border border-slate-800/50">
            <div className="flex items-center gap-3 text-slate-400">
                {icon}
                <span className="text-sm font-medium">{label}</span>
            </div>
            <span className="text-sm text-slate-200 font-medium">{value}</span>
        </div>
    );
}

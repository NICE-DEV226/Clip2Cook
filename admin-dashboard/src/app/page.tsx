'use client';

import { useEffect, useState } from 'react';
import { adminApi, User, CacheStats, Announcement } from '@/lib/api';
import { useNotifications } from '@/context/NotificationContext';
import {
  Users,
  Database,
  TrendingUp,
  ShieldCheck,
  RotateCcw,
  Save,
  Loader2
} from 'lucide-react';

export default function Dashboard() {
  const [users, setUsers] = useState<User[]>([]);
  const [cache, setCache] = useState<CacheStats | null>(null);
  const [announcement, setAnnouncement] = useState<Announcement | null>(null);
  const [loading, setLoading] = useState(true);
  const [updating, setUpdating] = useState(false);
  const { showToast, showConfirm } = useNotifications();

  useEffect(() => {
    fetchData();
  }, []);

  const fetchData = async () => {
    try {
      const [usersRes, cacheRes, annRes] = await Promise.all([
        adminApi.getUsers(),
        adminApi.getCacheStats(),
        adminApi.getAnnouncement()
      ]);
      setUsers(usersRes.users);
      setCache(cacheRes.stats);
      setAnnouncement(annRes);
    } catch (error) {
      console.error('Failed to fetch dashboard data', error);
      showToast('Erreur lors du chargement des données.', 'error');
    } finally {
      setLoading(false);
    }
  };

  const toggleTier = (userId: string, currentTier: string) => {
    const newTier = currentTier === 'FREE' ? 'PRO' : 'FREE';
    showConfirm({
      title: 'Changer le tier ?',
      message: `Voulez-vous passer l'utilisateur ${userId} en ${newTier} ?`,
      onConfirm: async () => {
        setUpdating(true);
        try {
          await adminApi.updateUserTier(userId, newTier);
          showToast(`Utilisateur ${userId} mis à jour.`);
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
      title: 'Réinitialiser ?',
      message: `Voulez-vous vider les crédits de l'utilisateur ${userId} ?`,
      type: 'info',
      onConfirm: async () => {
        setUpdating(true);
        try {
          await adminApi.resetUserUsage(userId);
          showToast('Crédits réinitialisés !');
          await fetchData();
        } catch (error) {
          showToast('Erreur lors de la réinitialisation.', 'error');
        } finally {
          setUpdating(false);
        }
      }
    });
  };

  const updateBanner = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    const formData = new FormData(e.currentTarget);
    const message = formData.get('message') as string;

    if (!message.trim()) {
      showToast('Le message ne peut pas être vide.', 'error');
      return;
    }

    setUpdating(true);
    try {
      await adminApi.updateAnnouncement(message);
      showToast('Annonce publiée !');
      await fetchData();
    } catch (error) {
      showToast('Erreur lors de la publication.', 'error');
    } finally {
      setUpdating(false);
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center h-[60vh]" suppressHydrationWarning>
        <Loader2 className="animate-spin text-orange-500 w-12 h-12" />
      </div>
    );
  }

  return (
    <div className="space-y-8 pb-20">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold tracking-tight">System Overview</h1>
        <p className="text-slate-400 mt-1">Monitor users, quotas, and platform status.</p>
      </div>

      {/* Stats Cards */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        <StatCard
          icon={<Users className="text-blue-500" />}
          label="Total Users"
          value={users.length.toString()}
          subValue={`${users.filter(u => u.tier === 'PRO').length} PRO members`}
        />
        <StatCard
          icon={<Database className="text-orange-500" />}
          label="Cache Storage"
          value={cache?.totalSizeMB ? `${cache.totalSizeMB} MB` : '0 MB'}
          subValue={`${cache?.itemCount || 0} cached recipes`}
        />
        <StatCard
          icon={<TrendingUp className="text-green-500" />}
          label="Weekly Growth"
          value="+12%"
          subValue="Real-time tracking"
        />
      </div>

      {/* Announcements */}
      <section className="glass rounded-2xl p-6">
        <div className="flex items-center gap-3 mb-6">
          <div className="p-2 bg-orange-500/10 rounded-lg">
            <TrendingUp size={20} className="text-orange-500" />
          </div>
          <h2 className="text-xl font-bold">Global User Announcement</h2>
        </div>
        <form onSubmit={updateBanner} className="flex gap-4">
          <input
            name="message"
            type="text"
            defaultValue={announcement?.message}
            placeholder="Diffuser un message à tous les utilisateurs..."
            className="flex-1 bg-slate-900 border border-slate-800 rounded-xl px-4 py-3 text-slate-200 outline-none focus:border-orange-500/50 transition-all font-medium"
          />
          <button
            type="submit"
            disabled={updating}
            className="bg-orange-500 hover:bg-orange-600 disabled:opacity-50 text-white font-bold py-3 px-6 rounded-xl flex items-center gap-2 transition-all cursor-pointer"
          >
            <Save size={18} />
            {updating ? 'Updating...' : 'Publish'}
          </button>
        </form>
      </section>

      {/* User Table */}
      <section className="glass rounded-2xl overflow-hidden">
        <div className="p-6 border-b border-slate-800 flex justify-between items-center">
          <h2 className="text-xl font-bold">User Management</h2>
          <div className="text-xs text-slate-500 font-mono">ID Tracking Active</div>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full text-left">
            <thead>
              <tr className="bg-slate-900/50 text-slate-400 text-xs uppercase tracking-widest font-bold">
                <th className="px-6 py-4">User Identity</th>
                <th className="px-6 py-4">Tier</th>
                <th className="px-6 py-4">Usage (Credits)</th>
                <th className="px-6 py-4">Status</th>
                <th className="px-6 py-4 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-800/50">
              {users.slice(0, 5).map((user) => (
                <tr key={user.userId} className="hover:bg-slate-800/30 transition-colors">
                  <td className="px-6 py-4 font-medium">{user.userId}</td>
                  <td className="px-6 py-4">
                    <span className={`px-2 py-1 rounded text-[10px] font-bold ${user.tier === 'PRO' ? 'bg-orange-500/20 text-orange-500' : 'bg-slate-700 text-slate-300'
                      }`}>
                      {user.tier}
                    </span>
                  </td>
                  <td className="px-6 py-4 font-mono text-sm">{user.usage}</td>
                  <td className="px-6 py-4">
                    <div className="flex items-center gap-1.5">
                      <div className="w-2 h-2 rounded-full bg-green-500 shadow-[0_0_8px_rgba(34,197,94,0.5)]"></div>
                      <span className="text-slate-400 text-sm">Active</span>
                    </div>
                  </td>
                  <td className="px-6 py-4 text-right">
                    <div className="flex items-center justify-end gap-2">
                      <button
                        onClick={() => toggleTier(user.userId, user.tier)}
                        className="p-2 hover:bg-orange-500/10 hover:text-orange-500 rounded-lg transition-all"
                      >
                        <ShieldCheck size={18} />
                      </button>
                      <button
                        onClick={() => resetUsage(user.userId)}
                        className="p-2 hover:bg-blue-500/10 hover:text-blue-500 rounded-lg transition-all"
                      >
                        <RotateCcw size={18} />
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
}

function StatCard({ icon, label, value, subValue }: { icon: React.ReactNode, label: string, value: string, subValue: string }) {
  return (
    <div className="glass p-6 rounded-2xl flex items-start gap-4">
      <div className="p-3 bg-slate-800/80 rounded-xl shadow-lg">
        {icon}
      </div>
      <div>
        <p className="text-slate-400 text-sm font-medium">{label}</p>
        <p className="text-2xl font-bold mt-0.5">{value}</p>
        <p className="text-slate-500 text-xs mt-1">{subValue}</p>
      </div>
    </div>
  );
}

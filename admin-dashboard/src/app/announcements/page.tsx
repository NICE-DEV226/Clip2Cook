'use client';

import { useEffect, useState } from 'react';
import { adminApi, Announcement } from '@/lib/api';
import { useNotifications } from '@/context/NotificationContext';
import {
    Megaphone,
    Save,
    Loader2,
    Clock,
    History
} from 'lucide-react';

export default function AnnouncementsPage() {
    const [announcement, setAnnouncement] = useState<Announcement | null>(null);
    const [loading, setLoading] = useState(true);
    const [updating, setUpdating] = useState(false);
    const { showToast } = useNotifications();

    useEffect(() => {
        fetchData();
    }, []);

    const fetchData = async () => {
        try {
            const annRes = await adminApi.getAnnouncement();
            setAnnouncement(annRes);
        } catch (error) {
            console.error('Failed to fetch announcement', error);
            showToast('Impossible de charger l\'annonce.', 'error');
        } finally {
            setLoading(false);
        }
    };

    const handleUpdate = async (e: React.FormEvent<HTMLFormElement>) => {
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
            showToast('L\'annonce a été publiée avec succès !');
            await fetchData();
        } catch (error) {
            showToast('Erreur lors de la publication.', 'error');
        } finally {
            setUpdating(false);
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
            <div>
                <h1 className="text-3xl font-bold tracking-tight">Global Announcements</h1>
                <p className="text-slate-400 mt-1">Send real-time alerts or news to all application users.</p>
            </div>

            <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
                <div className="lg:col-span-2 space-y-6">
                    <section className="glass rounded-2xl p-8 space-y-6">
                        <div className="flex items-center gap-3">
                            <div className="p-2 bg-orange-500/10 rounded-lg text-orange-500">
                                <Megaphone size={24} />
                            </div>
                            <h2 className="text-xl font-bold">Broadcast Center</h2>
                        </div>

                        <form onSubmit={handleUpdate} className="space-y-4">
                            <div className="space-y-2">
                                <label className="text-sm font-medium text-slate-400">Your Message</label>
                                <textarea
                                    name="message"
                                    rows={4}
                                    defaultValue={announcement?.message}
                                    placeholder="Enter the message you want to display to all users..."
                                    className="w-full bg-slate-900 border border-slate-800 rounded-xl px-4 py-3 text-slate-200 outline-none focus:border-orange-500/50 transition-all font-medium resize-none text-lg"
                                />
                            </div>

                            <div className="flex justify-end">
                                <button
                                    type="submit"
                                    disabled={updating}
                                    className="bg-orange-500 hover:bg-orange-600 disabled:opacity-50 text-white font-bold py-4 px-10 rounded-xl flex items-center gap-2 transition-all cursor-pointer shadow-lg shadow-orange-500/20"
                                >
                                    <Save size={20} />
                                    {updating ? 'Publishing...' : 'Publish Announcement'}
                                </button>
                            </div>
                        </form>
                    </section>

                    <div className="bg-blue-500/5 border border-blue-500/10 rounded-2xl p-6 flex items-start gap-4">
                        <Clock className="text-blue-500 mt-1" size={20} />
                        <p className="text-sm text-blue-200/70 leading-relaxed">
                            <strong>Tip:</strong> Keep messages concise. Users will see this in a top-banner layout in the Flutter app.
                            The change is instantaneous upon publication.
                        </p>
                    </div>
                </div>

                <div className="space-y-6">
                    <div className="glass rounded-2xl p-6 space-y-4">
                        <div className="flex items-center gap-2 text-slate-400 font-bold text-xs uppercase tracking-widest">
                            <History size={14} />
                            <span>Current Active Live</span>
                        </div>

                        <div className="p-4 bg-slate-900/80 rounded-xl border border-slate-800 italic text-slate-300">
                            "{announcement?.message || 'No active announcement'}"
                        </div>

                        <div className="pt-2 text-[10px] text-slate-600 flex justify-between uppercase font-bold tracking-tighter">
                            <span>Last Updated:</span>
                            <span>{announcement?.updatedAt ? new Date(announcement.updatedAt).toLocaleString() : 'N/A'}</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    );
}

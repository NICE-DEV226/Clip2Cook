'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
    LayoutDashboard,
    Users,
    Database,
    Megaphone,
    Settings,
    ChefHat,
    History as Activity
} from 'lucide-react';

export function Sidebar() {
    const pathname = usePathname();

    return (
        <div className="w-64 bg-slate-900 text-white min-h-screen p-6 flex flex-col border-r border-slate-800" suppressHydrationWarning>
            <div className="flex items-center gap-3 mb-10 px-2" suppressHydrationWarning>
                <ChefHat className="text-orange-500 w-8 h-8" />
                <span className="text-xl font-bold tracking-tight">Clip2Cook <span className="text-orange-500">Admin</span></span>
            </div>

            <nav className="flex-1 space-y-2">
                <NavLink href="/" icon={<LayoutDashboard size={20} />} label="Overview" active={pathname === '/'} />
                <NavLink href="/users" icon={<Users size={20} />} label="Manage Users" active={pathname === '/users'} />
                <NavLink href="/cache" icon={<Database size={20} />} label="Cache & Storage" active={pathname === '/cache'} />
                <NavLink href="/activity" icon={<Activity size={20} />} label="Live Activity" active={pathname === '/activity'} />
                <NavLink href="/announcements" icon={<Megaphone size={20} />} label="Announcements" active={pathname === '/announcements'} />
            </nav>

            <div className="mt-auto border-t border-slate-800 pt-6" suppressHydrationWarning>
                <NavLink href="/settings" icon={<Settings size={20} />} label="Portal Settings" active={pathname === '/settings'} />
                <div className="mt-4 p-3 bg-slate-800/50 rounded-lg text-xs text-slate-400" suppressHydrationWarning>
                    <p>Version 1.0.1 (Premium)</p>
                    <p className="mt-1">Connected to Fastify Backend</p>
                </div>
            </div>
        </div>
    );
}

function NavLink({ href, icon, label, active = false }: { href: string, icon: React.ReactNode, label: string, active?: boolean }) {
    return (
        <Link
            href={href}
            className={`flex items-center gap-3 px-3 py-2.5 rounded-lg transition-all ${active
                ? 'bg-orange-500/10 text-orange-500 font-medium border border-orange-500/20'
                : 'text-slate-400 hover:text-white hover:bg-slate-800'
                }`}
        >
            {icon}
            <span>{label}</span>
        </Link>
    );
}

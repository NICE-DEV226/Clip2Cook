'use client';

import { useNotifications } from '@/context/NotificationContext';
import {
    X,
    AlertCircle,
    CheckCircle2,
    Info,
    AlertTriangle
} from 'lucide-react';

export function Modal() {
    const { modal, closeModal } = useNotifications();

    if (!modal) return null;

    const isDanger = modal.type === 'danger';

    return (
        <div className="fixed inset-0 z-[100] flex items-center justify-center p-4" suppressHydrationWarning>
            {/* Overlay */}
            <div
                className="absolute inset-0 bg-slate-950/80 backdrop-blur-sm animate-overlay"
                onClick={closeModal}
            />

            {/* Content */}
            <div className="relative bg-slate-900 border border-slate-800 rounded-3xl shadow-2xl w-full max-w-md p-8 animate-modal">
                <div className="flex flex-col items-center text-center">
                    <div className={`p-4 rounded-full mb-6 ${isDanger ? 'bg-red-500/10 text-red-500' : 'bg-blue-500/10 text-blue-500'}`}>
                        {isDanger ? <AlertTriangle size={40} /> : <Info size={40} />}
                    </div>

                    <h3 className="text-2xl font-bold mb-2">{modal.title}</h3>
                    <p className="text-slate-400 mb-8 leading-relaxed">
                        {modal.message}
                    </p>

                    <div className="flex gap-4 w-full">
                        <button
                            onClick={closeModal}
                            className="flex-1 px-6 py-4 rounded-2xl bg-slate-800 hover:bg-slate-700 font-bold transition-all text-slate-300"
                        >
                            {modal.cancelLabel || 'Annuler'}
                        </button>
                        <button
                            onClick={() => {
                                modal.onConfirm();
                                closeModal();
                            }}
                            className={`flex-1 px-6 py-4 rounded-2xl font-bold transition-all shadow-lg text-white ${isDanger ? 'bg-red-500 hover:bg-red-600 shadow-red-500/20' : 'bg-orange-500 hover:bg-orange-600 shadow-orange-500/20'
                                }`}
                        >
                            {modal.confirmLabel || 'Confirmer'}
                        </button>
                    </div>
                </div>
            </div>
        </div>
    );
}

export function ToastContainer() {
    const { toasts, removeToast } = useNotifications();

    return (
        <div className="fixed bottom-8 right-8 z-[110] flex flex-col gap-3 max-w-sm w-full" suppressHydrationWarning>
            {toasts.map((toast) => (
                <div
                    key={toast.id}
                    className={`glass p-4 rounded-2xl flex items-center gap-4 animate-toast shadow-2xl border ${toast.type === 'error' ? 'border-red-500/20' : 'border-emerald-500/20'
                        }`}
                >
                    <div className={`p-2 rounded-lg ${toast.type === 'error' ? 'bg-red-500/10 text-red-500' :
                        toast.type === 'success' ? 'bg-emerald-500/10 text-emerald-500' :
                            'bg-blue-500/10 text-blue-500'
                        }`}>
                        {toast.type === 'error' ? <AlertCircle size={20} /> :
                            toast.type === 'success' ? <CheckCircle2 size={20} /> :
                                <Info size={20} />}
                    </div>
                    <p className="flex-1 text-sm font-medium text-slate-200">{toast.message}</p>
                    <button
                        onClick={() => removeToast(toast.id)}
                        className="text-slate-500 hover:text-white transition-colors"
                    >
                        <X size={16} />
                    </button>
                </div>
            ))}
        </div>
    );
}

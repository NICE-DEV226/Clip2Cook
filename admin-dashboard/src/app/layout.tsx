import type { Metadata } from "next";
import { Inter } from "next/font/google";
import "./globals.css";
import { Sidebar } from "@/components/Sidebar";
import { NotificationProvider } from "@/context/NotificationContext";
import { Modal, ToastContainer } from "@/components/Notifications";

const inter = Inter({ subsets: ["latin"] });

export const metadata: Metadata = {
  title: "Clip2Cook Admin | Platform Management",
  description: "Senior Management Dashboard for Clip2Cook SaaS",
  icons: {
    icon: "/favicon.ico?v=1",
    shortcut: "/favicon.ico?v=1",
    apple: "/logo.png?v=1",
  }
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en" className="dark">
      <body
        className={`${inter.className} bg-slate-950 text-slate-50 antialiased`}
        suppressHydrationWarning
      >
        <NotificationProvider>
          <div className="flex h-screen overflow-hidden" suppressHydrationWarning>
            <Sidebar />
            <main className="flex-1 overflow-y-auto bg-slate-950/50 p-8" suppressHydrationWarning>
              <div className="max-w-6xl mx-auto" suppressHydrationWarning>
                {children}
              </div>
            </main>
          </div>
          <Modal />
          <ToastContainer />
        </NotificationProvider>
      </body>
    </html>
  );
}

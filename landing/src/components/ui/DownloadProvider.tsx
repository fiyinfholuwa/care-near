"use client";

import { AnimatePresence, motion } from "framer-motion";
import { QRCodeSVG } from "qrcode.react";
import { Smartphone, X } from "lucide-react";
import { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState, type ReactNode } from "react";
import { siteConfig } from "@/config/site";
import { StoreBadges } from "./StoreBadges";
import { Toast, type ToastState } from "./Toast";
import { WaitlistForm } from "./WaitlistForm";

interface DownloadContextValue {
  open: () => void;
  close: () => void;
  notify: (kind: ToastState["kind"], message: string) => void;
}

const DownloadContext = createContext<DownloadContextValue | null>(null);

export function useDownload() {
  const ctx = useContext(DownloadContext);
  if (!ctx) throw new Error("useDownload must be used inside DownloadProvider");
  return ctx;
}

export function DownloadProvider({ children }: { children: ReactNode }) {
  const [isOpen, setOpen] = useState(false);
  const [toast, setToast] = useState<ToastState | null>(null);
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const lastFocus = useRef<HTMLElement | null>(null);
  const dialogRef = useRef<HTMLDivElement>(null);

  const open = useCallback(() => {
    lastFocus.current = document.activeElement as HTMLElement | null;
    setOpen(true);
  }, []);
  const close = useCallback(() => {
    setOpen(false);
    lastFocus.current?.focus();
  }, []);
  const notify = useCallback((kind: ToastState["kind"], message: string) => {
    if (timer.current) clearTimeout(timer.current);
    setToast({ id: Date.now(), kind, message });
    timer.current = setTimeout(() => setToast(null), 4500);
  }, []);

  useEffect(() => {
    if (!isOpen) return;
    const prev = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") close();
      if (e.key === "Tab" && dialogRef.current) {
        const nodes = dialogRef.current.querySelectorAll<HTMLElement>(
          'a[href], button:not([disabled]), input:not([disabled]), [tabindex]:not([tabindex="-1"])',
        );
        if (!nodes.length) return;
        const first = nodes[0];
        const last = nodes[nodes.length - 1];
        if (e.shiftKey && document.activeElement === first) {
          e.preventDefault();
          last.focus();
        } else if (!e.shiftKey && document.activeElement === last) {
          e.preventDefault();
          first.focus();
        }
      }
    };
    window.addEventListener("keydown", onKey);
    const t = setTimeout(() => dialogRef.current?.querySelector<HTMLElement>("button")?.focus(), 50);
    return () => {
      document.body.style.overflow = prev;
      window.removeEventListener("keydown", onKey);
      clearTimeout(t);
    };
  }, [isOpen, close]);

  const value = useMemo(() => ({ open, close, notify }), [open, close, notify]);

  return (
    <DownloadContext.Provider value={value}>
      {children}
      <AnimatePresence>
        {isOpen && (
          <motion.div
            className="fixed inset-0 z-[80] flex items-end justify-center bg-ink/60 p-0 backdrop-blur-sm sm:items-center sm:p-4"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            onClick={close}
          >
            <motion.div
              ref={dialogRef}
              role="dialog"
              aria-modal="true"
              aria-labelledby="download-title"
              initial={{ y: 60, opacity: 0, scale: 0.97 }}
              animate={{ y: 0, opacity: 1, scale: 1 }}
              exit={{ y: 60, opacity: 0 }}
              transition={{ type: "spring", damping: 26, stiffness: 300 }}
              onClick={(e) => e.stopPropagation()}
              className="relative max-h-[92dvh] w-full min-w-0 max-w-2xl overflow-y-auto overscroll-contain rounded-t-3xl bg-white p-5 pb-[max(1.25rem,env(safe-area-inset-bottom))] shadow-2xl sm:rounded-3xl sm:p-8"
            >
              <button
                type="button"
                onClick={close}
                aria-label="Close download dialog"
                className="absolute right-3 top-3 grid h-11 w-11 place-items-center rounded-full text-slate-500 transition hover:bg-slate-100 hover:text-ink"
              >
                <X className="h-5 w-5" />
              </button>

              <div className="flex items-center gap-3 pr-10">
                <span className="grid h-11 w-11 shrink-0 place-items-center rounded-2xl bg-mint text-primary">
                  <Smartphone className="h-5 w-5" aria-hidden="true" />
                </span>
                <div>
                  <h2 id="download-title" className="text-xl font-extrabold tracking-tight sm:text-2xl">
                    Get CareNear
                  </h2>
                  <p className="text-sm text-slate-500">Free to download. Finding nearby care is always free.</p>
                </div>
              </div>

              <div className="mt-6 grid grid-cols-1 gap-6 sm:grid-cols-[auto_minmax(0,1fr)] sm:items-center">
                <div className="mx-auto rounded-2xl border border-slate-200 bg-white p-3 shadow-sm">
                  <QRCodeSVG
                    value={siteConfig.downloadUrl}
                    size={148}
                    fgColor="#0f172a"
                    level="M"
                    title="QR code to download the CareNear app"
                  />
                  <p className="mt-2 text-center text-xs font-medium text-slate-500">Scan with your phone</p>
                </div>
                <div className="min-w-0">
                  <p className="mb-3 text-sm font-semibold text-slate-700">Or tap your store</p>
                  <StoreBadges />
                </div>
              </div>

              <div className="my-6 flex items-center gap-3 text-center text-xs font-semibold uppercase tracking-wider text-slate-400">
                <span className="h-px min-w-4 flex-1 bg-slate-200" />
                Not in your area yet?
                <span className="h-px flex-1 bg-slate-200" />
              </div>

              <p className="mb-3 text-sm text-slate-600">
                Join the waitlist and we&apos;ll tell you the moment CareNear launches near you.
              </p>
              <WaitlistForm />
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>
      <Toast toast={toast} />
    </DownloadContext.Provider>
  );
}

"use client";

import { AnimatePresence, motion } from "framer-motion";
import { Cookie, X } from "lucide-react";
import Link from "next/link";
import Script from "next/script";
import { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState, type ReactNode } from "react";
import { siteConfig } from "@/config/site";
import { COOKIE_CATEGORIES, readConsent, writeConsent, type Consent } from "@/lib/consent";

interface ConsentContextValue {
  consent: Consent | null;
  openSettings: () => void;
}

const ConsentContext = createContext<ConsentContextValue | null>(null);

export function useConsent() {
  const ctx = useContext(ConsentContext);
  if (!ctx) throw new Error("useConsent must be used inside CookieConsentProvider");
  return ctx;
}

export function CookieConsentProvider({ children }: { children: ReactNode }) {
  const [consent, setConsent] = useState<Consent | null>(null);
  const [ready, setReady] = useState(false);
  const [settingsOpen, setSettingsOpen] = useState(false);

  useEffect(() => {
    // Reading a cookie must happen after hydration.
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setConsent(readConsent());
    setReady(true);
  }, []);

  const save = useCallback((choice: { analytics: boolean; marketing: boolean }) => {
    setConsent(writeConsent(choice));
    setSettingsOpen(false);
  }, []);

  const value = useMemo(() => ({ consent, openSettings: () => setSettingsOpen(true) }), [consent]);
  const showBanner = ready && !consent && !settingsOpen;

  return (
    <ConsentContext.Provider value={value}>
      {children}
      <Analytics consent={consent} />
      <AnimatePresence>
        {showBanner && (
          <CookieBanner
            key="banner"
            onAcceptAll={() => save({ analytics: true, marketing: true })}
            onRejectAll={() => save({ analytics: false, marketing: false })}
            onCustomise={() => setSettingsOpen(true)}
          />
        )}
      </AnimatePresence>
      <AnimatePresence>
        {settingsOpen && (
          <CookieSettings key="settings" initial={consent} onSave={save} onClose={() => setSettingsOpen(false)} />
        )}
      </AnimatePresence>
    </ConsentContext.Provider>
  );
}

/** Google Analytics 4 loads only after analytics consent, and only when configured. */
function Analytics({ consent }: { consent: Consent | null }) {
  const id = siteConfig.gaMeasurementId;
  if (!id || !consent?.analytics) return null;
  return (
    <>
      <Script src={`https://www.googletagmanager.com/gtag/js?id=${id}`} strategy="afterInteractive" />
      <Script id="ga4-init" strategy="afterInteractive">
        {`window.dataLayer=window.dataLayer||[];function gtag(){dataLayer.push(arguments);}
gtag('consent','default',{ad_storage:'${consent.marketing ? "granted" : "denied"}',analytics_storage:'granted',ad_user_data:'${
          consent.marketing ? "granted" : "denied"
        }',ad_personalization:'denied'});
gtag('js',new Date());gtag('config','${id}',{anonymize_ip:true});`}
      </Script>
    </>
  );
}

function CookieBanner({
  onAcceptAll,
  onRejectAll,
  onCustomise,
}: {
  onAcceptAll: () => void;
  onRejectAll: () => void;
  onCustomise: () => void;
}) {
  return (
    <motion.section
      role="region"
      aria-label="Cookie consent"
      initial={{ y: 40, opacity: 0 }}
      animate={{ y: 0, opacity: 1 }}
      exit={{ y: 40, opacity: 0 }}
      transition={{ type: "spring", damping: 26, stiffness: 260 }}
      className="fixed inset-x-3 bottom-3 z-[80] mx-auto max-w-3xl rounded-3xl border border-slate-200 bg-white p-4 shadow-2xl shadow-ink/15 sm:inset-x-6 sm:bottom-6 sm:p-6"
    >
      <div className="flex gap-4 sm:items-start">
        <span className="hidden h-11 w-11 shrink-0 place-items-center rounded-2xl bg-mint text-primary sm:grid">
          <Cookie className="h-6 w-6" aria-hidden="true" />
        </span>
        <div className="min-w-0 flex-1">
          <h2 className="flex items-center gap-2 text-base font-bold text-ink">
            <Cookie className="h-5 w-5 text-primary sm:hidden" aria-hidden="true" />
            We use cookies
          </h2>
          <p className="mt-1 text-sm leading-relaxed text-slate-600">
            Necessary cookies keep this site working. With your permission we also use analytics and marketing cookies
            to improve CareNear. We never use cookies to collect health information.{" "}
            <Link href="/cookies" className="font-semibold text-primary underline-offset-2 hover:underline">
              Cookie Policy
            </Link>
          </p>
          <div className="mt-4 grid grid-cols-2 gap-2 sm:flex sm:flex-wrap">
            <button
              type="button"
              onClick={onAcceptAll}
              className="col-span-2 min-h-11 rounded-full bg-primary px-5 text-sm font-semibold text-white transition hover:bg-primary-dark"
            >
              Accept all
            </button>
            <button
              type="button"
              onClick={onRejectAll}
              className="min-h-11 rounded-full border border-slate-300 px-5 text-sm font-semibold text-ink transition hover:border-ink"
            >
              Reject <span className="hidden sm:inline">non-essential</span>
            </button>
            <button
              type="button"
              onClick={onCustomise}
              className="min-h-11 rounded-full px-5 text-sm font-semibold text-primary transition hover:bg-mint"
            >
              Customise
            </button>
          </div>
        </div>
      </div>
    </motion.section>
  );
}

function CookieSettings({
  initial,
  onSave,
  onClose,
}: {
  initial: Consent | null;
  onSave: (c: { analytics: boolean; marketing: boolean }) => void;
  onClose: () => void;
}) {
  const [choice, setChoice] = useState({ analytics: initial?.analytics ?? false, marketing: initial?.marketing ?? false });
  const dialogRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const previous = document.activeElement as HTMLElement | null;
    dialogRef.current?.querySelector<HTMLElement>("button, input")?.focus();
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") onClose();
    };
    document.addEventListener("keydown", onKey);
    document.body.style.overflow = "hidden";
    return () => {
      document.removeEventListener("keydown", onKey);
      document.body.style.overflow = "";
      previous?.focus();
    };
  }, [onClose]);

  return (
    <motion.div
      className="fixed inset-0 z-[95] flex items-end justify-center bg-ink/50 p-3 backdrop-blur-sm sm:items-center"
      initial={{ opacity: 0 }}
      animate={{ opacity: 1 }}
      exit={{ opacity: 0 }}
      onClick={onClose}
    >
      <motion.div
        ref={dialogRef}
        role="dialog"
        aria-modal="true"
        aria-labelledby="cookie-settings-title"
        initial={{ y: 30, scale: 0.98 }}
        animate={{ y: 0, scale: 1 }}
        exit={{ y: 30, opacity: 0 }}
        onClick={(e) => e.stopPropagation()}
        className="max-h-[calc(100dvh-1.5rem)] w-full max-w-lg overflow-y-auto rounded-3xl bg-white p-6 shadow-2xl"
      >
        <div className="flex items-start justify-between gap-4">
          <div>
            <h2 id="cookie-settings-title" className="text-xl font-extrabold text-ink">
              Cookie settings
            </h2>
            <p className="mt-1 text-sm text-slate-600">Choose which cookies we may use. You can change this any time from the footer.</p>
          </div>
          <button
            type="button"
            onClick={onClose}
            aria-label="Close cookie settings"
            className="grid h-11 w-11 shrink-0 place-items-center rounded-full hover:bg-slate-100"
          >
            <X className="h-5 w-5" aria-hidden="true" />
          </button>
        </div>

        <ul className="mt-5 space-y-3">
          {COOKIE_CATEGORIES.map((c) => {
            const checked = c.required ? true : choice[c.key as "analytics" | "marketing"];
            const id = `cookie-${c.key}`;
            return (
              <li key={c.key} className="rounded-2xl border border-slate-200 p-4">
                <div className="flex items-center justify-between gap-4">
                  <label htmlFor={id} className="font-semibold text-ink">
                    {c.title}
                  </label>
                  <button
                    id={id}
                    type="button"
                    role="switch"
                    aria-checked={checked}
                    disabled={c.required}
                    onClick={() => setChoice((s) => ({ ...s, [c.key]: !s[c.key as "analytics" | "marketing"] }))}
                    className={`relative h-7 w-12 shrink-0 rounded-full transition ${
                      checked ? "bg-primary" : "bg-slate-300"
                    } ${c.required ? "cursor-not-allowed opacity-60" : ""}`}
                  >
                    <span
                      className={`absolute top-1 h-5 w-5 rounded-full bg-white shadow transition-all ${checked ? "left-6" : "left-1"}`}
                    />
                    <span className="sr-only">{checked ? "On" : "Off"}</span>
                  </button>
                </div>
                <p className="mt-1.5 text-sm text-slate-600">{c.description}</p>
                {c.required && <p className="mt-1 text-xs font-semibold text-primary">Always on</p>}
              </li>
            );
          })}
        </ul>

        <div className="mt-6 grid grid-cols-1 gap-2 sm:grid-cols-3">
          <button
            type="button"
            onClick={() => onSave({ analytics: false, marketing: false })}
            className="min-h-11 rounded-full border border-slate-300 px-4 text-sm font-semibold text-ink hover:border-ink"
          >
            Reject all
          </button>
          <button
            type="button"
            onClick={() => onSave(choice)}
            className="min-h-11 rounded-full border border-primary px-4 text-sm font-semibold text-primary hover:bg-mint"
          >
            Save choices
          </button>
          <button
            type="button"
            onClick={() => onSave({ analytics: true, marketing: true })}
            className="min-h-11 rounded-full bg-primary px-4 text-sm font-semibold text-white hover:bg-primary-dark"
          >
            Accept all
          </button>
        </div>
        <p className="mt-4 text-center text-xs text-slate-500">
          Read our{" "}
          <Link href="/cookies" className="font-semibold text-primary hover:underline" onClick={onClose}>
            Cookie Policy
          </Link>{" "}
          and{" "}
          <Link href="/privacy" className="font-semibold text-primary hover:underline" onClick={onClose}>
            Privacy Policy
          </Link>
          .
        </p>
      </motion.div>
    </motion.div>
  );
}

/** Footer link that reopens the settings (withdrawing consent is as easy as giving it). */
export function CookieSettingsButton({ className }: { className?: string }) {
  const { openSettings } = useConsent();
  return (
    <button type="button" onClick={openSettings} className={className}>
      Cookie settings
    </button>
  );
}

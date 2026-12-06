import { siteConfig } from "@/config/site";

/**
 * Cookie consent, stored in a first-party cookie so it is readable on every
 * page (and by the server if needed). Nigeria Data Protection Act 2023:
 * consent must be specific, freely given and as easy to withdraw as to give,
 * so non-essential categories default to OFF until the visitor opts in.
 */

export const CONSENT_COOKIE = "cn_consent";
export const CONSENT_VERSION = 1;
const MAX_AGE_DAYS = 180;

export type ConsentCategory = "necessary" | "analytics" | "marketing";

export interface Consent {
  version: number;
  necessary: true;
  analytics: boolean;
  marketing: boolean;
  /** ISO timestamp of the decision, kept as the consent record. */
  decidedAt: string;
}

export const COOKIE_CATEGORIES: {
  key: ConsentCategory;
  title: string;
  description: string;
  required?: boolean;
}[] = [
  {
    key: "necessary",
    title: "Strictly necessary",
    description: "Keep the site secure and remember your cookie choice. These cannot be switched off.",
    required: true,
  },
  {
    key: "analytics",
    title: "Analytics",
    description:
      "Help us see which pages are useful (Google Analytics 4). Anonymised, never linked to any health information.",
  },
  {
    key: "marketing",
    title: "Marketing",
    description: "Measure our ads and referral campaigns so we spend less reaching people who need CareNear.",
  },
];

/** Cookies the site may set, listed on the Cookie Policy page. */
export const COOKIE_TABLE = [
  { name: CONSENT_COOKIE, category: "Strictly necessary", purpose: "Stores your cookie choices", duration: "6 months", provider: "CareNear" },
  { name: "_ga", category: "Analytics", purpose: "Distinguishes visitors for anonymous statistics", duration: "2 years", provider: "Google" },
  { name: "_ga_<ID>", category: "Analytics", purpose: "Keeps session state for Google Analytics 4", duration: "2 years", provider: "Google" },
  { name: "_gcl_au", category: "Marketing", purpose: "Measures ad conversions (only with marketing consent)", duration: "3 months", provider: "Google" },
];

export function readConsent(): Consent | null {
  if (typeof document === "undefined") return null;
  const raw = document.cookie
    .split("; ")
    .find((c) => c.startsWith(`${CONSENT_COOKIE}=`))
    ?.slice(CONSENT_COOKIE.length + 1);
  if (!raw) return null;
  try {
    const parsed = JSON.parse(decodeURIComponent(raw)) as Consent;
    // A new policy version asks again.
    return parsed.version === CONSENT_VERSION ? parsed : null;
  } catch {
    return null;
  }
}

export function writeConsent(choice: { analytics: boolean; marketing: boolean }): Consent {
  const consent: Consent = {
    version: CONSENT_VERSION,
    necessary: true,
    analytics: choice.analytics,
    marketing: choice.marketing,
    decidedAt: new Date().toISOString(),
  };
  const secure = window.location.protocol === "https:" ? "; Secure" : "";
  document.cookie = `${CONSENT_COOKIE}=${encodeURIComponent(JSON.stringify(consent))}; Max-Age=${
    MAX_AGE_DAYS * 24 * 60 * 60
  }; Path=/; SameSite=Lax${secure}`;
  if (!choice.analytics) clearAnalyticsCookies();
  void recordConsent(consent);
  return consent;
}

/** Withdrawing consent removes cookies that were already set. */
function clearAnalyticsCookies() {
  const host = window.location.hostname;
  document.cookie.split("; ").forEach((c) => {
    const name = c.split("=")[0];
    if (name.startsWith("_ga") || name.startsWith("_gcl")) {
      for (const domain of ["", `; Domain=${host}`, `; Domain=.${host.split(".").slice(-2).join(".")}`]) {
        document.cookie = `${name}=; Max-Age=0; Path=/${domain}`;
      }
    }
  });
}

/** Keeps an auditable consent log on the backend when one is configured. */
async function recordConsent(consent: Consent) {
  const base = siteConfig.apiBaseUrl.replace(/\/$/, "");
  if (!base) return;
  try {
    await fetch(`${base}/api/v1/consents`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ type: "cookies", ...consent }),
      keepalive: true,
    });
  } catch {
    // Consent is still stored locally; logging is best-effort.
  }
}

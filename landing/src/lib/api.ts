import { siteConfig } from "@/config/site";

export type WaitlistRole = "patient" | "doctor" | "facility";

export interface WaitlistPayload {
  email: string;
  role: WaitlistRole;
  city?: string;
}

export interface WaitlistResult {
  ok: boolean;
  message: string;
  position?: number;
}

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

export function isValidEmail(email: string): boolean {
  return EMAIL_RE.test(email.trim());
}

async function mockSubmit(payload: WaitlistPayload): Promise<WaitlistResult> {
  await new Promise((r) => setTimeout(r, 700));
  const position = 1200 + (payload.email.length * 37) % 800;
  return {
    ok: true,
    message: "You're on the list. We'll email you when CareNear opens in your area.",
    position,
  };
}

/**
 * Joins the waitlist. Uses a local mock when NEXT_PUBLIC_API_BASE_URL is unset,
 * otherwise POSTs to `${base}/api/v1/waitlist`.
 */
export async function submitWaitlist(payload: WaitlistPayload): Promise<WaitlistResult> {
  if (!isValidEmail(payload.email)) {
    return { ok: false, message: "Please enter a valid email address." };
  }
  const base = siteConfig.apiBaseUrl.replace(/\/$/, "");
  if (!base) return mockSubmit(payload);

  try {
    const res = await fetch(`${base}/api/v1/waitlist`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ ...payload, email: payload.email.trim() }),
    });
    const data = (await res.json().catch(() => ({}))) as Partial<WaitlistResult>;
    if (!res.ok) {
      return { ok: false, message: data.message || "Something went wrong. Please try again." };
    }
    return {
      ok: true,
      message: data.message || "You're on the list.",
      position: data.position,
    };
  } catch {
    return { ok: false, message: "Network error. Check your connection and try again." };
  }
}

export type ContactTopic = "support" | "doctors" | "facilities" | "partnerships" | "press" | "privacy";

export interface ContactPayload {
  name: string;
  email: string;
  topic: ContactTopic;
  message: string;
}

/**
 * Sends a contact message. Mocked when NEXT_PUBLIC_API_BASE_URL is unset,
 * otherwise POSTs to `${base}/api/v1/contact`.
 */
export async function submitContact(payload: ContactPayload): Promise<{ ok: boolean; message: string }> {
  if (payload.name.trim().length < 2) return { ok: false, message: "Please tell us your name." };
  if (!isValidEmail(payload.email)) return { ok: false, message: "Please enter a valid email address." };
  if (payload.message.trim().length < 10) return { ok: false, message: "Please add a little more detail (10+ characters)." };

  const base = siteConfig.apiBaseUrl.replace(/\/$/, "");
  if (!base) {
    await new Promise((r) => setTimeout(r, 700));
    return { ok: true, message: "Thanks – we'll reply within one working day." };
  }
  try {
    const res = await fetch(`${base}/api/v1/contact`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ ...payload, email: payload.email.trim() }),
    });
    const data = (await res.json().catch(() => ({}))) as { message?: string };
    return res.ok
      ? { ok: true, message: data.message || "Thanks – we'll reply within one working day." }
      : { ok: false, message: data.message || "Something went wrong. Please try again." };
  } catch {
    return { ok: false, message: "Network error. Check your connection and try again." };
  }
}

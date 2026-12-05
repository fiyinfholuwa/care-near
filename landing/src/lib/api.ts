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

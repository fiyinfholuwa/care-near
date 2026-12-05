"use client";

import { useState, type FormEvent } from "react";
import { Loader2, Send } from "lucide-react";
import { isValidEmail, submitWaitlist, type WaitlistRole } from "@/lib/api";
import { useDownload } from "./DownloadProvider";

const roles: { id: WaitlistRole; label: string }[] = [
  { id: "patient", label: "Patient" },
  { id: "doctor", label: "Doctor" },
  { id: "facility", label: "Facility" },
];

export function WaitlistForm({ defaultRole = "patient", compact = false }: { defaultRole?: WaitlistRole; compact?: boolean }) {
  const { notify } = useDownload();
  const [email, setEmail] = useState("");
  const [role, setRole] = useState<WaitlistRole>(defaultRole);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  async function onSubmit(e: FormEvent) {
    e.preventDefault();
    if (!isValidEmail(email)) {
      setError("Please enter a valid email address.");
      return;
    }
    setError(null);
    setLoading(true);
    const res = await submitWaitlist({ email, role, city: "Lagos" });
    setLoading(false);
    if (res.ok) {
      setEmail("");
      notify("success", res.position ? `${res.message} You're #${res.position.toLocaleString()} in line.` : res.message);
    } else {
      setError(res.message);
      notify("error", res.message);
    }
  }

  return (
    <form onSubmit={onSubmit} noValidate className="w-full">
      {!compact && (
        <fieldset className="mb-3 flex flex-wrap gap-2">
          <legend className="sr-only">I am joining as</legend>
          {roles.map((r) => (
            <label
              key={r.id}
              className={`inline-flex min-h-11 cursor-pointer items-center rounded-full px-4 text-sm font-semibold transition has-[:focus-visible]:ring-2 has-[:focus-visible]:ring-accent ${
                role === r.id ? "bg-primary text-white" : "bg-slate-100 text-slate-600 hover:bg-mint"
              }`}
            >
              <input
                type="radio"
                name="role"
                value={r.id}
                checked={role === r.id}
                onChange={() => setRole(r.id)}
                className="sr-only"
              />
              {r.label}
            </label>
          ))}
        </fieldset>
      )}
      <div className="flex flex-col gap-2 sm:flex-row">
        <label htmlFor={`waitlist-email-${compact ? "c" : "f"}`} className="sr-only">
          Email address
        </label>
        <input
          id={`waitlist-email-${compact ? "c" : "f"}`}
          type="email"
          inputMode="email"
          autoComplete="email"
          placeholder="you@example.com"
          value={email}
          onChange={(e) => {
            setEmail(e.target.value);
            if (error) setError(null);
          }}
          aria-invalid={!!error}
          aria-describedby={error ? "waitlist-error" : undefined}
          className="min-w-0 flex-1 rounded-xl border border-slate-200 bg-white px-4 py-3 text-ink placeholder:text-slate-400 focus:border-accent focus:outline-none focus:ring-2 focus:ring-accent/30"
        />
        <button
          type="submit"
          disabled={loading}
          className="inline-flex items-center justify-center gap-2 rounded-xl bg-primary px-5 py-3 font-semibold text-white transition hover:bg-primary-dark disabled:opacity-70"
        >
          {loading ? <Loader2 className="h-4 w-4 animate-spin" aria-hidden="true" /> : <Send className="h-4 w-4" aria-hidden="true" />}
          Join waitlist
        </button>
      </div>
      {error && (
        <p id="waitlist-error" role="alert" className="mt-2 text-sm font-medium text-coral">
          {error}
        </p>
      )}
    </form>
  );
}

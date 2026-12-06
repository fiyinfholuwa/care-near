"use client";

import { Loader2, Send } from "lucide-react";
import { useState, type FormEvent } from "react";
import { useDownload } from "@/components/ui/DownloadProvider";
import { submitContact, type ContactTopic } from "@/lib/api";

const topics: { value: ContactTopic; label: string }[] = [
  { value: "support", label: "Help with the app" },
  { value: "doctors", label: "Joining as a doctor" },
  { value: "facilities", label: "Listing my pharmacy, hospital or lab" },
  { value: "partnerships", label: "Partnerships & corporate plans" },
  { value: "press", label: "Press" },
  { value: "privacy", label: "Privacy & data request" },
];

export function ContactForm() {
  const { notify } = useDownload();
  const [form, setForm] = useState({ name: "", email: "", topic: "support" as ContactTopic, message: "" });
  const [sending, setSending] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function onSubmit(e: FormEvent) {
    e.preventDefault();
    setSending(true);
    setError(null);
    const res = await submitContact(form);
    setSending(false);
    if (!res.ok) {
      setError(res.message);
      return;
    }
    notify("success", res.message);
    setForm({ name: "", email: "", topic: form.topic, message: "" });
  }

  const field =
    "mt-1.5 block w-full rounded-xl border border-slate-300 bg-white px-4 py-3 text-ink outline-none transition focus:border-primary focus:ring-2 focus:ring-primary/20";

  return (
    <form onSubmit={onSubmit} noValidate className="space-y-4 rounded-3xl border border-slate-200 bg-white p-6 shadow-sm sm:p-8">
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
        <label className="block text-sm font-semibold text-ink">
          Your name
          <input className={field} value={form.name} autoComplete="name" onChange={(e) => setForm({ ...form, name: e.target.value })} required />
        </label>
        <label className="block text-sm font-semibold text-ink">
          Email
          <input
            className={field}
            type="email"
            value={form.email}
            autoComplete="email"
            onChange={(e) => setForm({ ...form, email: e.target.value })}
            required
          />
        </label>
      </div>
      <label className="block text-sm font-semibold text-ink">
        What is it about?
        <select className={field} value={form.topic} onChange={(e) => setForm({ ...form, topic: e.target.value as ContactTopic })}>
          {topics.map((t) => (
            <option key={t.value} value={t.value}>
              {t.label}
            </option>
          ))}
        </select>
      </label>
      <label className="block text-sm font-semibold text-ink">
        Message
        <textarea
          className={`${field} min-h-36`}
          value={form.message}
          onChange={(e) => setForm({ ...form, message: e.target.value })}
          placeholder="Please don't include medical details here. For care, use the app."
          required
        />
      </label>
      {error && (
        <p role="alert" className="text-sm font-semibold text-coral">
          {error}
        </p>
      )}
      <button
        type="submit"
        disabled={sending}
        className="inline-flex min-h-12 w-full items-center justify-center gap-2 rounded-full bg-primary px-6 font-semibold text-white transition hover:bg-primary-dark disabled:opacity-60 sm:w-auto"
      >
        {sending ? <Loader2 className="h-5 w-5 animate-spin" aria-hidden="true" /> : <Send className="h-5 w-5" aria-hidden="true" />}
        {sending ? "Sending…" : "Send message"}
      </button>
    </form>
  );
}

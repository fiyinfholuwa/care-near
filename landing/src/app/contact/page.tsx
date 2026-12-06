import type { Metadata } from "next";
import { AlertTriangle, Mail, MessageCircle, Stethoscope, Store } from "lucide-react";
import { ContactForm } from "@/components/pages/ContactForm";
import { PageShell } from "@/components/pages/PageShell";
import { siteConfig } from "@/config/site";

export const metadata: Metadata = {
  title: "Contact | CareNear",
  description: "Get in touch with the CareNear team for support, doctor onboarding, facility listings or partnerships.",
};

const channels = [
  { icon: MessageCircle, title: "WhatsApp support", body: siteConfig.whatsapp, note: "Replies in about 5 minutes, 7am – 11pm" },
  { icon: Mail, title: "Email", body: siteConfig.supportEmail, note: "Replies within one working day" },
  { icon: Stethoscope, title: "Doctors", body: "doctors@carenear.ng", note: "Onboarding, verification and payouts" },
  { icon: Store, title: "Pharmacies, hospitals & labs", body: "facilities@carenear.ng", note: "Claim or register your listing" },
];

export default function ContactPage() {
  return (
    <PageShell eyebrow="Contact" title="We're here to help." intro={<p>Questions about the app, joining as a doctor, or listing your facility? Send us a message.</p>}>
      <div className="mt-2 rounded-2xl border border-coral/30 bg-coral/10 p-4 text-sm font-medium text-ink">
        <p className="flex items-start gap-2">
          <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0 text-coral" aria-hidden="true" />
          In a medical emergency, call {siteConfig.emergencyNumber} or go to the nearest emergency facility. This form is not monitored for emergencies.
        </p>
      </div>
      <div className="mt-10 grid grid-cols-1 gap-10 lg:grid-cols-[1fr_1.4fr]">
        <ul className="min-w-0 space-y-4">
          {channels.map((c) => (
            <li key={c.title} className="flex gap-4 rounded-2xl border border-slate-200 bg-white p-5">
              <span className="grid h-11 w-11 shrink-0 place-items-center rounded-xl bg-mint text-primary">
                <c.icon className="h-5 w-5" aria-hidden="true" />
              </span>
              <div className="min-w-0">
                <p className="font-semibold text-ink">{c.title}</p>
                <p className="break-words text-primary">{c.body}</p>
                <p className="text-sm text-slate-500">{c.note}</p>
              </div>
            </li>
          ))}
          <li className="rounded-2xl bg-ink p-5 text-sm text-white/80">
            <p className="font-semibold text-white">Lagos office</p>
            <p className="mt-1">Yaba, Lagos Mainland · Mon – Fri, 9am – 5pm</p>
          </li>
        </ul>
        <div className="min-w-0">
          <ContactForm />
        </div>
      </div>
    </PageShell>
  );
}

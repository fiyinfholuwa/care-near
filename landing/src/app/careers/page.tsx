import type { Metadata } from "next";
import Link from "next/link";
import { Briefcase, Code2, HeartPulse, Map, Megaphone, Stethoscope } from "lucide-react";
import { PageShell } from "@/components/pages/PageShell";

export const metadata: Metadata = {
  title: "Careers | CareNear",
  description: "Help build healthcare that is five minutes away. Teams and how to apply at CareNear.",
};

const teams = [
  { icon: Code2, title: "Engineering", body: "Mobile, web, geospatial search and low-bandwidth video." },
  { icon: Stethoscope, title: "Clinical", body: "Doctors, clinical governance and quality sampling." },
  { icon: Map, title: "Field & data", body: "Mapping and verifying pharmacies, clinics and labs across Lagos." },
  { icon: HeartPulse, title: "Patient support", body: "Fast, kind help on WhatsApp and in-app chat." },
  { icon: Megaphone, title: "Growth", body: "Partnerships with estates, offices and universities." },
  { icon: Briefcase, title: "Operations & finance", body: "Verification, payouts and compliance." },
];

export default function CareersPage() {
  return (
    <PageShell
      eyebrow="Careers"
      title="Build healthcare that is five minutes away."
      intro={<p>We are a small team preparing the Lagos pilot. If you care about getting people the right care faster, we would like to hear from you.</p>}
    >
      <h2 className="mt-2 text-2xl font-bold text-ink">Teams</h2>
      <ul className="mt-6 grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {teams.map((t) => (
          <li key={t.title} className="rounded-2xl border border-slate-200 bg-white p-6">
            <t.icon className="h-6 w-6 text-primary" aria-hidden="true" />
            <h3 className="mt-3 font-bold text-ink">{t.title}</h3>
            <p className="mt-1 text-sm text-slate-600">{t.body}</p>
          </li>
        ))}
      </ul>
      <section className="mt-12 rounded-3xl border border-slate-200 bg-mint/40 p-8">
        <h2 className="text-xl font-bold text-ink">Open roles</h2>
        <p className="mt-2 text-slate-700">
          Open roles are posted here as they open. Until then, send your CV and a short note about what you would like to work on to{" "}
          <a href="mailto:careers@carenear.ng" className="font-semibold text-primary hover:underline">careers@carenear.ng</a>.
        </p>
        <p className="mt-4 text-sm text-slate-600">
          Are you a doctor looking for flexible consult hours? You don&apos;t need a job opening —{" "}
          <Link href="/#for-doctors" className="font-semibold text-primary hover:underline">apply as a doctor</Link>.
        </p>
      </section>
    </PageShell>
  );
}

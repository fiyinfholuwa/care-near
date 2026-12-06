import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { HeartHandshake, MapPin, ShieldCheck, Signal } from "lucide-react";
import { PageShell } from "@/components/pages/PageShell";
import { images } from "@/data/images";

export const metadata: Metadata = {
  title: "About | CareNear",
  description: "CareNear's mission: everyone within five minutes of knowing where to get care, and within five minutes of a doctor.",
};

const values = [
  { icon: MapPin, title: "Close by, for real", body: "Walking times come from real routes, and every listing shows when it was last verified." },
  { icon: ShieldCheck, title: "Trust is earned", body: "Every doctor is licence-checked and every facility verified before it earns a badge. Badges can't be bought." },
  { icon: Signal, title: "Built for weak networks", body: "Video drops to audio, then chat, so a poor connection never ends your consultation." },
  { icon: HeartHandshake, title: "Your data, your call", body: "Health records are encrypted, never sold, and shared only with your consent." },
];

export default function AboutPage() {
  return (
    <PageShell
      eyebrow="About CareNear"
      title="Healthcare, five minutes away."
      intro={
        <p>
          When you feel unwell, two questions matter: do I need to go somewhere, and if so, where is the closest trustworthy place that is open right now? CareNear answers both, in one app.
        </p>
      }
    >
      <div className="relative mt-2 aspect-[16/7] overflow-hidden rounded-3xl">
        <Image src={images.lagos} alt="Lagos skyline at dusk" fill sizes="(min-width: 1024px) 896px, 100vw" className="object-cover" />
      </div>
      <section className="mt-12 grid grid-cols-1 gap-8 md:grid-cols-2">
        <div className="min-w-0">
          <h2 className="text-2xl font-bold text-ink">Our mission</h2>
          <p className="mt-3 leading-relaxed text-slate-700">
            Everyone should be within five minutes of knowing exactly where to get care, and within five minutes of a doctor. We start in Lagos and Abuja, where long queues, outdated facility information and doctor shortages make simple care hard to reach.
          </p>
        </div>
        <div className="min-w-0">
          <h2 className="text-2xl font-bold text-ink">How we work</h2>
          <p className="mt-3 leading-relaxed text-slate-700">
            We bring care discovery and care delivery into one loop: find care, consult a doctor, get a prescription, and pick it up at the nearest open pharmacy. Doctors set their own hours and get paid weekly; pharmacies, clinics and labs list for free.
          </p>
        </div>
      </section>
      <section className="mt-12">
        <h2 className="text-2xl font-bold text-ink">What we stand for</h2>
        <ul className="mt-6 grid grid-cols-1 gap-4 sm:grid-cols-2">
          {values.map((v) => (
            <li key={v.title} className="rounded-2xl border border-slate-200 bg-white p-6">
              <v.icon className="h-7 w-7 text-primary" aria-hidden="true" />
              <h3 className="mt-3 font-bold text-ink">{v.title}</h3>
              <p className="mt-1 text-sm leading-relaxed text-slate-600">{v.body}</p>
            </li>
          ))}
        </ul>
      </section>
      <section className="mt-12 rounded-3xl bg-gradient-to-br from-primary-dark to-primary p-8 text-white">
        <h2 className="text-2xl font-bold">Clinical safety comes first</h2>
        <p className="mt-2 max-w-2xl text-white/80">
          A clinical advisory board reviews our red-flag rules, prescribing safeguards and doctor quality sampling. CareNear never replaces emergency services.
        </p>
        <div className="mt-6 flex flex-wrap gap-3">
          <Link href="/careers" className="inline-flex min-h-11 items-center rounded-full bg-white px-5 font-semibold text-primary">Join the team</Link>
          <Link href="/contact" className="inline-flex min-h-11 items-center rounded-full border border-white/40 px-5 font-semibold">Contact us</Link>
        </div>
      </section>
    </PageShell>
  );
}

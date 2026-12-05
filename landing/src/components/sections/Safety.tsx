import { BadgeCheck, Lock, ShieldCheck, Siren } from "lucide-react";
import { safety } from "@/data/content";
import { Reveal } from "@/components/ui/Reveal";
import { SectionHeading } from "@/components/ui/SectionHeading";

const icons = [ShieldCheck, BadgeCheck, Lock, Siren];

export function Safety() {
  return (
    <section id="safety" aria-labelledby="safety-title" className="bg-gradient-to-b from-white to-mint/40 py-16 sm:py-24">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <SectionHeading id="safety-title" eyebrow="Safety and privacy" title={safety.title} body={safety.body} />
        <div className="mt-14 grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4">
          {safety.pillars.map((p, i) => {
            const Icon = icons[i];
            const emergency = i === 3;
            return (
              <Reveal key={p.title} delay={i * 0.08}>
                <article className="group h-full rounded-3xl bg-white p-6 shadow-sm ring-1 ring-slate-100 transition hover:-translate-y-1 hover:shadow-xl">
                  <span className={`grid h-12 w-12 place-items-center rounded-2xl transition group-hover:scale-110 ${emergency ? "bg-coral/15 text-coral" : "bg-mint text-primary"}`}>
                    <Icon className="h-6 w-6" aria-hidden="true" />
                  </span>
                  <h3 className="mt-5 text-lg font-bold">{p.title}</h3>
                  <p className="mt-2 text-sm leading-relaxed text-slate-600">{p.body}</p>
                </article>
              </Reveal>
            );
          })}
        </div>
      </div>
    </section>
  );
}

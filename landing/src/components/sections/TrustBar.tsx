import { trustStats } from "@/data/content";
import { CountUp } from "@/components/ui/CountUp";

export function TrustBar() {
  return (
    <section aria-label="CareNear in numbers" className="border-y border-slate-200/70 bg-white">
      <div className="mx-auto grid max-w-7xl grid-cols-2 gap-x-4 gap-y-6 px-4 py-10 sm:px-6 lg:grid-cols-4 lg:px-8">
        {trustStats.map((s) => (
          <div key={s.label} className="min-w-0 text-center lg:border-r lg:border-slate-200 lg:last:border-0">
            <p className="text-2xl font-extrabold tracking-tight text-primary min-[400px]:text-3xl sm:text-4xl">
              {"prefix" in s && s.prefix}
              <CountUp to={s.value} />
              {s.suffix}
            </p>
            <p className="mt-1 text-sm font-medium text-slate-500">{s.label}</p>
          </div>
        ))}
      </div>
      <p className="pb-4 text-center text-xs text-slate-400">Pilot targets shown; live figures published at launch.</p>
    </section>
  );
}

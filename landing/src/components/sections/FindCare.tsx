"use client";

import { AnimatePresence, motion } from "framer-motion";
import { BadgeCheck, Check, Footprints, Info, Siren, Star } from "lucide-react";
import Image from "next/image";
import { useMemo, useState } from "react";
import { findCare } from "@/data/content";
import { nearbyPlaces, radiusOptions, type RadiusMinutes } from "@/data/facilities";
import { images } from "@/data/images";
import { Reveal } from "@/components/ui/Reveal";

const statusStyle = {
  open: "text-primary",
  closing: "text-amber-600",
  closed: "text-slate-400",
} as const;

export function FindCare() {
  const [radius, setRadius] = useState<RadiusMinutes>(5);
  const [openOnly, setOpenOnly] = useState(false);
  const [verifiedOnly, setVerifiedOnly] = useState(false);

  const { results, expandedTo } = useMemo(() => {
    const filter = (r: number) =>
      nearbyPlaces.filter(
        (p) => p.walk <= r && (!openOnly || p.status !== "closed") && (!verifiedOnly || p.verified),
      );
    let r: RadiusMinutes = radius;
    let list = filter(r);
    // PRD GEO-S1: fewer than 3 results → auto-expand radius with a message.
    for (const next of radiusOptions) {
      if (list.length >= 3 || next <= r) continue;
      r = next;
      list = filter(r);
    }
    return { results: list, expandedTo: r !== radius ? r : null };
  }, [radius, openOnly, verifiedOnly]);

  return (
    <section id="find-care" aria-labelledby="find-title" className="bg-white py-16 sm:py-24">
      <div className="mx-auto grid max-w-7xl grid-cols-1 items-start gap-14 px-4 sm:px-6 lg:grid-cols-2 lg:px-8">
        <div className="min-w-0">
          <Reveal>
            <p className="mb-3 text-sm font-semibold uppercase tracking-[0.18em] text-primary">Find care near you</p>
            <h2 id="find-title" className="text-3xl font-extrabold tracking-tight sm:text-4xl">{findCare.title}</h2>
            <p className="mt-4 text-lg leading-relaxed text-slate-600">{findCare.body}</p>
          </Reveal>
          <ul className="mt-8 space-y-3">
            {findCare.bullets.map((b, i) => (
              <Reveal key={b} delay={i * 0.06}>
                <li className="flex items-start gap-3 font-medium">
                  <span className="grid h-6 w-6 shrink-0 place-items-center rounded-full bg-mint text-primary">
                    <Check className="h-4 w-4" aria-hidden="true" />
                  </span>
                  {b}
                </li>
              </Reveal>
            ))}
          </ul>
          <Reveal delay={0.2}>
            <div className="relative mt-10 h-56 overflow-hidden rounded-3xl">
              <Image src={images.lagos} alt="Aerial view of Lagos, Nigeria" fill sizes="(min-width: 1024px) 50vw, 100vw" className="object-cover" />
              <div className="absolute inset-0 bg-gradient-to-t from-ink/80 via-ink/10 to-transparent" />
              <a
                href="tel:112"
                className="absolute bottom-4 left-4 right-4 flex flex-wrap items-center justify-between gap-x-3 gap-y-1 rounded-2xl bg-coral px-4 py-3 font-semibold text-white sm:px-5 sm:py-4 shadow-lg transition hover:brightness-105"
              >
                <span className="flex items-center gap-2">
                  <Siren className="h-5 w-5" aria-hidden="true" /> Emergency? Call 112 now
                </span>
                <span className="text-xs font-medium opacity-90">In the app: one tap to the nearest ER</span>
              </a>
            </div>
          </Reveal>
        </div>

        <Reveal delay={0.1} className="min-w-0">
          <div className="rounded-[2rem] bg-bg p-4 ring-1 ring-slate-200 sm:p-7">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <p className="font-bold">Near Victoria Island</p>
              <p className="text-xs font-medium text-slate-500">Demo data</p>
            </div>
            <div role="radiogroup" aria-label="Walking radius" className="mt-4 grid grid-cols-4 gap-1.5 sm:flex sm:flex-wrap sm:gap-2">
              {radiusOptions.map((r) => (
                <button
                  key={r}
                  type="button"
                  role="radio"
                  aria-checked={radius === r}
                  onClick={() => setRadius(r)}
                  className={`relative min-h-11 whitespace-nowrap rounded-full px-1 py-2 text-sm font-semibold transition sm:px-4 ${
                    radius === r ? "text-white" : "bg-white text-slate-600 ring-1 ring-slate-200 hover:ring-primary"
                  }`}
                >
                  {radius === r && <motion.span layoutId="radius-pill" className="absolute inset-0 -z-0 rounded-full bg-primary" />}
                  <span className="relative">{r} min</span>
                </button>
              ))}
            </div>
            <div className="mt-3 flex flex-wrap gap-2">
              {[
                { label: "Open now", on: openOnly, set: setOpenOnly },
                { label: "Verified", on: verifiedOnly, set: setVerifiedOnly },
              ].map((f) => (
                <button
                  key={f.label}
                  type="button"
                  aria-pressed={f.on}
                  onClick={() => f.set(!f.on)}
                  className={`min-h-11 rounded-full px-4 py-2 text-sm font-semibold transition ${
                    f.on ? "bg-mint text-primary-dark ring-1 ring-primary" : "bg-white text-slate-600 ring-1 ring-slate-200"
                  }`}
                >
                  {f.on && "✓ "}
                  {f.label}
                </button>
              ))}
            </div>

            <AnimatePresence>
              {expandedTo && (
                <motion.p
                  initial={{ opacity: 0, height: 0 }}
                  animate={{ opacity: 1, height: "auto" }}
                  exit={{ opacity: 0, height: 0 }}
                  className="mt-4 flex items-center gap-2 overflow-hidden rounded-xl bg-amber-50 px-3 py-2 text-sm text-amber-800"
                  role="status"
                >
                  <Info className="h-4 w-4 shrink-0" aria-hidden="true" />
                  Fewer than 3 places within {radius} min, so we expanded to {expandedTo} min.
                </motion.p>
              )}
            </AnimatePresence>

            <ul className="mt-4 space-y-2.5" aria-live="polite">
              <AnimatePresence initial={false}>
                {results.map((p) => (
                  <motion.li
                    key={p.name}
                    layout
                    initial={{ opacity: 0, x: -12 }}
                    animate={{ opacity: 1, x: 0 }}
                    exit={{ opacity: 0, x: 12 }}
                    className="flex items-center justify-between gap-3 rounded-2xl bg-white p-3 shadow-sm sm:p-4"
                  >
                    <div className="min-w-0">
                      <p className="flex min-w-0 flex-wrap items-center gap-x-1.5 gap-y-0.5 font-semibold leading-snug">
                        <span className="break-words">{p.name}</span>
                        {p.verified ? (
                          <BadgeCheck className="h-4 w-4 shrink-0 text-primary" aria-label="Verified" />
                        ) : (
                          <span className="shrink-0 rounded bg-slate-100 px-1.5 text-xs font-semibold text-slate-500">Unverified</span>
                        )}
                      </p>
                      <p className="text-xs text-slate-500">
                        {p.type} · <span className={statusStyle[p.status]}>{p.hours}</span>
                      </p>
                    </div>
                    <div className="shrink-0 text-right">
                      <p className="flex items-center justify-end gap-1 text-sm font-bold text-primary">
                        <Footprints className="h-4 w-4" aria-hidden="true" /> {p.walk} min
                      </p>
                      <p className="flex items-center justify-end gap-0.5 text-xs text-slate-500">
                        <Star className="h-3 w-3 fill-amber-400 text-amber-400" aria-hidden="true" /> {p.rating}
                      </p>
                    </div>
                  </motion.li>
                ))}
              </AnimatePresence>
            </ul>
            <p className="mt-4 text-center text-xs text-slate-500">
              {results.length} places · ranked by travel time, open now, verified status and rating
            </p>
          </div>
        </Reveal>
      </div>
    </section>
  );
}

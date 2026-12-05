"use client";

import { AnimatePresence, motion, useInView, useReducedMotion } from "framer-motion";
import { BadgeCheck, MessageSquareText, Pill, Search, Stethoscope, Video } from "lucide-react";
import { useEffect, useRef, useState } from "react";
import { steps } from "@/data/content";
import { SectionHeading } from "@/components/ui/SectionHeading";

const icons = [Search, Video, Pill];
const STEP_MS = 4500;

function StepPreview({ step }: { step: number }) {
  if (step === 0)
    return (
      <div className="space-y-3">
        <div className="flex min-w-0 items-center gap-2 rounded-2xl bg-white px-4 py-3 text-sm text-slate-500 shadow-sm">
          <Search className="h-4 w-4 text-primary" aria-hidden="true" /> I have a fever and a headache…
        </div>
        <div className="flex flex-wrap gap-2">
          {["Fever", "Headache", "2 days", "No chest pain"].map((t) => (
            <span key={t} className="rounded-full bg-mint px-3 py-1 text-xs font-semibold text-primary-dark">{t}</span>
          ))}
        </div>
        <div className="rounded-2xl bg-white p-4 text-sm shadow-sm">
          <p className="font-semibold">Suggested: General Practitioner</p>
          <p className="text-slate-500">No red-flag symptoms detected.</p>
        </div>
      </div>
    );
  if (step === 1)
    return (
      <div className="space-y-3">
        <div className="rounded-2xl bg-white p-4 shadow-sm">
          <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">Waiting room</p>
          <p className="mt-1 text-lg font-bold">You&apos;re #2 in line</p>
          <div className="mt-3 h-2 overflow-hidden rounded-full bg-slate-100">
            <motion.div className="h-full rounded-full bg-accent" initial={{ width: "10%" }} animate={{ width: "78%" }} transition={{ duration: 3 }} />
          </div>
          <p className="mt-2 text-xs text-slate-500">Estimated wait: 2 min</p>
        </div>
        <div className="flex items-center gap-3 rounded-2xl bg-ink p-4 text-white">
          <Stethoscope className="h-5 w-5 text-accent" aria-hidden="true" />
          <div className="text-sm">
            <p className="font-semibold">Dr. Adaeze joined</p>
            <p className="text-white/60">Video · switches to audio on weak network</p>
          </div>
        </div>
      </div>
    );
  return (
    <div className="space-y-3">
      <div className="rounded-2xl bg-white p-4 shadow-sm">
        <div className="flex items-center justify-between">
          <p className="font-bold">e-Prescription</p>
          <BadgeCheck className="h-5 w-5 text-primary" aria-hidden="true" />
        </div>
        <p className="mt-1 text-sm text-slate-600">Paracetamol 500mg · 2 tabs × 3 daily · 3 days</p>
      </div>
      <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">Get it near you</p>
      {[["Greenleaf Pharmacy", "4 min"], ["Lekki Care Pharmacy", "7 min"]].map(([n, t]) => (
        <div key={n} className="flex items-center justify-between gap-2 rounded-2xl bg-white px-4 py-3 text-sm shadow-sm">
          <span className="font-semibold">{n}</span>
          <span className="shrink-0 rounded-full bg-mint px-2 py-0.5 text-xs font-semibold text-primary-dark">{t} walk</span>
        </div>
      ))}
    </div>
  );
}

export function HowItWorks() {
  const [active, setActive] = useState(0);
  const [paused, setPaused] = useState(false);
  const ref = useRef<HTMLDivElement>(null);
  const inView = useInView(ref, { margin: "-20%" });
  const reduce = useReducedMotion();
  const running = inView && !paused && !reduce;

  useEffect(() => {
    if (!running) return;
    const t = setTimeout(() => setActive((a) => (a + 1) % steps.length), STEP_MS);
    return () => clearTimeout(t);
  }, [active, running]);

  return (
    <section id="how-it-works" aria-labelledby="how-title" className="py-16 sm:py-24">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <SectionHeading id="how-title" eyebrow="How it works" title="Care in three simple steps" />
        <div
          ref={ref}
          className="mt-14 grid grid-cols-1 items-center gap-10 lg:grid-cols-2"
          onMouseEnter={() => setPaused(true)}
          onMouseLeave={() => setPaused(false)}
        >
          <ol className="min-w-0 space-y-4" role="tablist" aria-label="Steps">
            {steps.map((s, i) => {
              const Icon = icons[i];
              const isActive = i === active;
              return (
                <li key={s.title}>
                  <button
                    type="button"
                    role="tab"
                    aria-selected={isActive}
                    aria-controls="how-panel"
                    onClick={() => setActive(i)}
                    className={`relative w-full overflow-hidden rounded-3xl p-5 text-left transition sm:p-6 ${
                      isActive ? "bg-white shadow-xl shadow-primary/10 ring-1 ring-mint" : "hover:bg-white/60"
                    }`}
                  >
                    <div className="flex gap-4">
                      <span className={`grid h-12 w-12 shrink-0 place-items-center rounded-2xl transition ${isActive ? "bg-primary text-white" : "bg-mint text-primary"}`}>
                        <Icon className="h-5 w-5" aria-hidden="true" />
                      </span>
                      <div className="min-w-0">
                        <p className="text-xs font-bold uppercase tracking-widest text-slate-400">Step {i + 1}</p>
                        <h3 className="mt-1 text-lg font-bold">{s.title}</h3>
                        <p className="mt-1 text-slate-600">{s.body}</p>
                      </div>
                    </div>
                    {isActive && running && (
                      <motion.span
                        key={`bar-${active}`}
                        className="absolute bottom-0 left-0 h-1 bg-accent"
                        initial={{ width: "0%" }}
                        animate={{ width: "100%" }}
                        transition={{ duration: STEP_MS / 1000, ease: "linear" }}
                      />
                    )}
                  </button>
                </li>
              );
            })}
          </ol>
          <div id="how-panel" role="tabpanel" aria-live="polite" className="relative min-w-0 rounded-[2rem] bg-gradient-to-br from-mint via-white to-mint/40 p-5 shadow-inner sm:p-8">
            <div className="absolute right-6 top-6 flex items-center gap-1.5 text-xs font-semibold text-primary">
              <MessageSquareText className="h-4 w-4" aria-hidden="true" /> Live preview
            </div>
            <AnimatePresence mode="wait">
              <motion.div
                key={active}
                initial={{ opacity: 0, y: 16 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0, y: -16 }}
                transition={{ duration: 0.35 }}
                className="mt-8"
              >
                <StepPreview step={active} />
              </motion.div>
            </AnimatePresence>
          </div>
        </div>
      </div>
    </section>
  );
}

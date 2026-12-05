"use client";

import { AnimatePresence, motion } from "framer-motion";
import { Footprints } from "lucide-react";
import { useState } from "react";
import { categories, type CategoryId } from "@/data/facilities";
import { SectionHeading } from "@/components/ui/SectionHeading";

export function Categories() {
  const [active, setActive] = useState<CategoryId>("pharmacy");
  const current = categories.find((c) => c.id === active)!;

  return (
    <section id="categories" aria-labelledby="cat-title" className="bg-white py-16 sm:py-24">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <SectionHeading id="cat-title" eyebrow="Categories" title="Every kind of care, on one map" body="Medical and wellness kept separate, so your results stay clean." />
        <div className="mt-12 grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-5">
          {categories.map((c, i) => {
            const isActive = c.id === active;
            return (
              <motion.button
                key={c.id}
                type="button"
                aria-pressed={isActive}
                onClick={() => setActive(c.id)}
                onMouseEnter={() => setActive(c.id)}
                onFocus={() => setActive(c.id)}
                initial={{ opacity: 0, y: 16 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true }}
                transition={{ delay: i * 0.04 }}
                whileHover={{ y: -4 }}
                className={`flex min-w-0 flex-col items-center gap-2 rounded-2xl p-4 text-center transition sm:p-5 ${
                  isActive
                    ? c.id === "emergency"
                      ? "bg-coral text-white shadow-lg shadow-coral/30"
                      : "bg-primary text-white shadow-lg shadow-primary/30"
                    : "bg-bg ring-1 ring-slate-200 hover:ring-primary"
                }`}
              >
                <span className="text-3xl" aria-hidden="true">{c.emoji}</span>
                <span className="break-words text-sm font-semibold">{c.label}</span>
              </motion.button>
            );
          })}
        </div>
        <div className="mx-auto mt-8 max-w-3xl" aria-live="polite">
          <AnimatePresence mode="wait">
            <motion.div
              key={current.id}
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -10 }}
              transition={{ duration: 0.25 }}
              className="grid grid-cols-1 gap-3 sm:grid-cols-2"
            >
              {current.examples.map((e) => (
                <div key={e.name} className="flex items-center justify-between gap-3 rounded-2xl bg-bg p-4 ring-1 ring-slate-200">
                  <div className="min-w-0">
                    <p className="font-semibold">{e.name}</p>
                    <p className="text-xs text-slate-500">{e.open}</p>
                  </div>
                  <span className="flex shrink-0 items-center gap-1 rounded-full bg-mint px-3 py-1 text-xs font-bold text-primary-dark">
                    <Footprints className="h-3.5 w-3.5" aria-hidden="true" /> {e.walk} min
                  </span>
                </div>
              ))}
            </motion.div>
          </AnimatePresence>
          <p className="mt-3 text-center text-xs text-slate-400">Example listings for illustration</p>
        </div>
      </div>
    </section>
  );
}

"use client";

import { AnimatePresence, motion } from "framer-motion";
import { Check, MapPin } from "lucide-react";
import { useState } from "react";
import { pricingNote, pricingPlans, type BillingCycle } from "@/data/content";
import { SectionHeading } from "@/components/ui/SectionHeading";
import { useDownload } from "@/components/ui/DownloadProvider";

const naira = (n: number) => `₦${n.toLocaleString("en-NG")}`;

export function Pricing() {
  const { open } = useDownload();
  const [cycle, setCycle] = useState<BillingCycle>("monthly");

  return (
    <section id="pricing" aria-labelledby="pricing-title" className="bg-white py-16 sm:py-24">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <SectionHeading id="pricing-title" eyebrow="Pricing" title="Simple pricing. No surprises." />
        <div className="mt-8 flex justify-center">
          <div role="radiogroup" aria-label="Billing cycle" className="relative inline-flex rounded-full bg-bg p-1 ring-1 ring-slate-200">
            {(["monthly", "yearly"] as const).map((c) => (
              <button
                key={c}
                type="button"
                role="radio"
                aria-checked={cycle === c}
                onClick={() => setCycle(c)}
                className={`relative min-h-11 rounded-full px-5 py-2 text-sm font-semibold capitalize transition sm:px-6 ${cycle === c ? "text-white" : "text-slate-600"}`}
              >
                {cycle === c && <motion.span layoutId="cycle-pill" className="absolute inset-0 rounded-full bg-primary" />}
                <span className="relative">
                  {c}
                  {c === "yearly" && <span className={`ml-1.5 rounded-full px-1.5 py-0.5 text-xs ${cycle === c ? "bg-white/20" : "bg-mint text-primary"}`}>Save 15%</span>}
                </span>
              </button>
            ))}
          </div>
        </div>

        <div className="mt-12 grid grid-cols-1 gap-6 lg:grid-cols-3">
          {pricingPlans.map((p, idx) => {
            const price = p.price[cycle];
            return (
              <motion.article
                key={p.id}
                initial={{ opacity: 0, y: 24 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true }}
                transition={{ delay: idx * 0.1 }}
                className={`relative flex min-w-0 flex-col rounded-[2rem] p-6 transition sm:p-8 hover:-translate-y-1 ${
                  p.highlighted ? "bg-ink text-white shadow-2xl shadow-primary/20 lg:scale-105" : "bg-bg ring-1 ring-slate-200"
                }`}
              >
                {p.highlighted && (
                  <span className="absolute -top-3 left-1/2 -translate-x-1/2 rounded-full bg-accent px-4 py-1 text-xs font-bold text-ink">Most popular</span>
                )}
                <h3 className="text-lg font-bold">{p.name}</h3>
                <p className={`mt-1 text-sm ${p.highlighted ? "text-white/60" : "text-slate-500"}`}>{p.description}</p>
                <div className="mt-6 flex flex-wrap items-baseline gap-x-1 gap-y-0.5">
                  {p.id === "payg" && <span className={`text-sm ${p.highlighted ? "text-white/60" : "text-slate-500"}`}>from</span>}
                  <AnimatePresence mode="popLayout" initial={false}>
                    <motion.span
                      key={`${p.id}-${price}`}
                      initial={{ y: -16, opacity: 0 }}
                      animate={{ y: 0, opacity: 1 }}
                      exit={{ y: 16, opacity: 0 }}
                      className="text-3xl font-extrabold tracking-tight sm:text-4xl"
                    >
                      {naira(price)}
                    </motion.span>
                  </AnimatePresence>
                  <span className={`text-sm ${p.highlighted ? "text-white/60" : "text-slate-500"}`}>{p.unit}</span>
                </div>
                {cycle === "yearly" && p.id !== "payg" && (
                  <p className="mt-1 text-xs text-accent">Billed {naira(price * 12)} yearly</p>
                )}
                <ul className="mt-6 flex-1 space-y-3">
                  {p.features.map((f) => (
                    <li key={f} className="flex items-start gap-2 text-sm">
                      <Check className={`mt-0.5 h-4 w-4 shrink-0 ${p.highlighted ? "text-accent" : "text-primary"}`} aria-hidden="true" />
                      {f}
                    </li>
                  ))}
                </ul>
                <button
                  type="button"
                  onClick={open}
                  aria-haspopup="dialog"
                  className={`mt-8 min-h-11 rounded-full py-3.5 font-semibold transition ${
                    p.highlighted ? "bg-accent text-ink hover:bg-mint" : "bg-white text-ink ring-1 ring-slate-200 hover:ring-primary"
                  }`}
                >
                  {p.cta}
                </button>
              </motion.article>
            );
          })}
        </div>
        <p className="mt-10 flex items-center justify-center gap-2 text-center font-semibold text-primary">
          <MapPin className="h-5 w-5" aria-hidden="true" /> {pricingNote}
        </p>
        <p className="mt-1 text-center text-xs text-slate-400">Prices are indicative and in Nigerian Naira.</p>
      </div>
    </section>
  );
}

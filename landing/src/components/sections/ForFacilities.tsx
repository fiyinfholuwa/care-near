"use client";

import { motion } from "framer-motion";
import { ArrowRight, BadgeCheck } from "lucide-react";
import Image from "next/image";
import { useState } from "react";
import { forFacilities } from "@/data/content";
import { images } from "@/data/images";
import { Reveal } from "@/components/ui/Reveal";
import { useDownload } from "@/components/ui/DownloadProvider";

export function ForFacilities() {
  const { open } = useDownload();
  const [done, setDone] = useState(1);

  return (
    <section id="for-facilities" aria-labelledby="forfac-title" className="py-16 sm:py-24">
      <div className="mx-auto grid max-w-7xl grid-cols-1 items-center gap-14 px-4 sm:px-6 lg:grid-cols-2 lg:px-8">
        <Reveal className="min-w-0">
          <div className="relative">
            <div className="relative aspect-[5/4] overflow-hidden rounded-[2rem]">
              <Image src={images.pharmacist} alt="Pharmacist checking medication on the shelves" fill sizes="(min-width: 1024px) 45vw, 100vw" className="object-cover" />
            </div>
            <motion.div
              animate={{ scale: done === forFacilities.steps.length ? 1 : 0.9, opacity: done === forFacilities.steps.length ? 1 : 0.6 }}
              className="absolute -bottom-6 left-3 right-3 flex items-center gap-3 rounded-2xl bg-white p-4 shadow-xl sm:left-auto sm:right-6"
            >
              <BadgeCheck className={`h-8 w-8 shrink-0 ${done === forFacilities.steps.length ? "text-primary" : "text-slate-300"}`} aria-hidden="true" />
              <div>
                <p className="font-bold">Greenlife Pharmacy</p>
                <p className="text-xs text-slate-500">{done === forFacilities.steps.length ? "Verified · last checked today" : "Verification in progress"}</p>
              </div>
            </motion.div>
          </div>
        </Reveal>
        <div className="min-w-0">
          <Reveal>
            <p className="mb-3 text-sm font-semibold uppercase tracking-[0.18em] text-primary">For pharmacies and clinics</p>
            <h2 id="forfac-title" className="text-3xl font-extrabold tracking-tight sm:text-4xl">{forFacilities.title}</h2>
            <p className="mt-4 text-lg leading-relaxed text-slate-600">{forFacilities.body}</p>
          </Reveal>
          <ol className="mt-8 space-y-2">
            {forFacilities.steps.map((s, i) => {
              const complete = i < done;
              return (
                <li key={s}>
                  <button
                    type="button"
                    onClick={() => setDone(i + 1)}
                    className="flex w-full items-center gap-4 rounded-2xl p-3 text-left transition hover:bg-white"
                  >
                    <span className={`grid h-9 w-9 shrink-0 place-items-center rounded-full text-sm font-bold transition ${complete ? "bg-primary text-white" : "bg-slate-200 text-slate-500"}`}>
                      {complete ? "✓" : i + 1}
                    </span>
                    <span className={`font-medium ${complete ? "text-ink" : "text-slate-500"}`}>{s}</span>
                  </button>
                </li>
              );
            })}
          </ol>
          <p className="ml-3 mt-1 text-xs text-slate-400">Tap a step to preview the claim flow.</p>
          <button
            type="button"
            onClick={open}
            aria-haspopup="dialog"
            className="group mt-8 inline-flex items-center gap-2 rounded-full bg-primary px-7 py-4 font-semibold text-white shadow-lg shadow-primary/25 transition hover:-translate-y-0.5 hover:bg-primary-dark"
          >
            {forFacilities.cta}
            <ArrowRight className="h-5 w-5 transition group-hover:translate-x-1" aria-hidden="true" />
          </button>
        </div>
      </div>
    </section>
  );
}

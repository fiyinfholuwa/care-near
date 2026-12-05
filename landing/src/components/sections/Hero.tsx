"use client";

import { motion, useReducedMotion } from "framer-motion";
import { ArrowRight, Download, ShieldCheck, Star } from "lucide-react";
import Image from "next/image";
import { hero } from "@/data/content";
import { portraits } from "@/data/images";
import { useDownload } from "@/components/ui/DownloadProvider";
import { PhoneMockup } from "./PhoneMockup";

export function Hero() {
  const { open } = useDownload();
  const reduce = useReducedMotion();
  const words = hero.headline.split(" ");

  return (
    <section id="top" aria-labelledby="hero-title" className="relative overflow-hidden pb-20 pt-28 sm:pt-32 lg:pb-28">
      <div aria-hidden="true" className="pointer-events-none absolute inset-0 -z-10">
        <div className="absolute -top-40 right-[-10%] h-[520px] w-[520px] rounded-full bg-mint/70 blur-3xl" />
        <div className="absolute bottom-0 left-[-10%] h-[380px] w-[380px] rounded-full bg-accent/15 blur-3xl" />
      </div>

      <div className="mx-auto grid max-w-7xl grid-cols-1 items-center gap-14 px-4 sm:px-6 lg:grid-cols-2 lg:px-8">
        <div className="min-w-0">
          <motion.p
            initial={reduce ? false : { opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            className="mb-5 inline-flex items-center gap-2 rounded-full bg-white px-3 py-1.5 text-xs font-semibold text-primary shadow-sm ring-1 ring-mint"
          >
            <span className="relative flex h-2 w-2">
              <span className="absolute inline-flex h-full w-full rounded-full bg-accent opacity-75 motion-safe:animate-ping" />
              <span className="relative inline-flex h-2 w-2 rounded-full bg-accent" />
            </span>
            Now live in Lagos & Abuja
          </motion.p>

          <h1 id="hero-title" className="text-[2.1rem] font-extrabold leading-[1.08] tracking-tight break-words min-[400px]:text-4xl sm:text-5xl lg:text-6xl">
            {words.map((w, i) => (
              <motion.span
                key={`${w}-${i}`}
                className={`inline-block pr-[0.25em] ${w.startsWith("five") || w.startsWith("minutes") ? "bg-gradient-to-r from-primary to-accent bg-clip-text text-transparent" : ""}`}
                initial={reduce ? false : { opacity: 0, y: 24 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: 0.1 + i * 0.08, duration: 0.5 }}
              >
                {w}
              </motion.span>
            ))}
          </h1>

          <motion.p
            initial={reduce ? false : { opacity: 0, y: 16 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.5 }}
            className="mt-6 max-w-xl text-lg leading-relaxed text-slate-600"
          >
            {hero.subheadline}
          </motion.p>

          <motion.div
            initial={reduce ? false : { opacity: 0, y: 16 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.65 }}
            className="mt-8 flex flex-col gap-3 sm:flex-row"
          >
            <button
              type="button"
              onClick={open}
              aria-haspopup="dialog"
              className="group inline-flex items-center justify-center gap-2 rounded-full bg-primary px-7 py-4 text-base font-semibold text-white shadow-xl shadow-primary/30 transition hover:-translate-y-0.5 hover:bg-primary-dark"
            >
              <Download className="h-5 w-5" aria-hidden="true" />
              {hero.primaryCta}
            </button>
            <button
              type="button"
              onClick={open}
              aria-haspopup="dialog"
              className="group inline-flex items-center justify-center gap-2 rounded-full bg-white px-7 py-4 text-base font-semibold text-ink shadow-md ring-1 ring-slate-200 transition hover:-translate-y-0.5 hover:ring-primary"
            >
              {hero.secondaryCta}
              <ArrowRight className="h-5 w-5 transition group-hover:translate-x-1" aria-hidden="true" />
            </button>
          </motion.div>

          <p className="mt-4 text-sm text-slate-500">{hero.microcopy}</p>

          <div className="mt-8 flex flex-wrap items-center gap-4">
            <div className="flex -space-x-3">
              {Object.values(portraits).map((src, i) => (
                <Image
                  key={src}
                  src={src}
                  alt=""
                  width={40}
                  height={40}
                  className="h-10 w-10 rounded-full border-2 border-white object-cover"
                  style={{ zIndex: 10 - i }}
                />
              ))}
            </div>
            <div className="text-sm">
              <p className="flex items-center gap-1 font-semibold">
                {[0, 1, 2, 3, 4].map((i) => (
                  <Star key={i} className="h-4 w-4 fill-amber-400 text-amber-400" aria-hidden="true" />
                ))}
                <span className="ml-1">4.8</span>
              </p>
              <p className="flex flex-wrap items-center gap-1 text-slate-500">
                <ShieldCheck className="h-4 w-4 text-primary" aria-hidden="true" /> Licence-checked doctors only
              </p>
            </div>
          </div>
        </div>

        <PhoneMockup />
      </div>
    </section>
  );
}

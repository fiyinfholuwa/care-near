"use client";

import Image from "next/image";
import { motion, useReducedMotion } from "framer-motion";
import { BadgeCheck, Footprints, Mic, PhoneOff, Search, Video } from "lucide-react";
import { useEffect, useState } from "react";
import { images } from "@/data/images";

const pins = [
  { x: "28%", y: "30%", color: "bg-primary", label: "Pharmacy" },
  { x: "68%", y: "24%", color: "bg-accent", label: "Clinic" },
  { x: "60%", y: "58%", color: "bg-coral", label: "Emergency" },
  { x: "22%", y: "64%", color: "bg-primary-dark", label: "Lab" },
];

const cards = [
  { name: "Greenleaf Pharmacy", meta: "4 min walk", status: "Open until 11pm" },
  { name: "Palmgrove Family Clinic", meta: "5 min walk", status: "Open until 8pm" },
  { name: "ClearPath Diagnostics", meta: "6 min walk", status: "Closes in 40 min" },
];

export function PhoneMockup() {
  const reduce = useReducedMotion();
  const [idx, setIdx] = useState(0);
  const [seconds, setSeconds] = useState(134);

  useEffect(() => {
    if (reduce) return;
    const a = setInterval(() => setIdx((i) => (i + 1) % cards.length), 3200);
    const b = setInterval(() => setSeconds((s) => s + 1), 1000);
    return () => {
      clearInterval(a);
      clearInterval(b);
    };
  }, [reduce]);

  const card = cards[idx];
  const mm = String(Math.floor(seconds / 60)).padStart(2, "0");
  const ss = String(seconds % 60).padStart(2, "0");

  return (
    <div className="relative mx-auto w-full max-w-[380px]" aria-label="CareNear app preview" role="img">
      <div className="absolute inset-0 -z-10 rounded-full sm:-inset-8 bg-gradient-to-tr from-accent/30 via-mint to-transparent blur-3xl" />

      {/* Phone */}
      <div className="relative mx-auto h-[520px] w-[252px] max-w-full rounded-[2.4rem] border-[8px] min-[380px]:h-[580px] min-[380px]:w-[280px] min-[380px]:rounded-[2.8rem] min-[380px]:border-[10px] sm:h-[600px] sm:w-[290px] border-ink bg-ink shadow-2xl shadow-primary/30 motion-safe:animate-float">
        <div className="absolute left-1/2 top-2 z-20 h-6 w-24 -translate-x-1/2 rounded-full bg-ink" />
        <div className="relative h-full w-full overflow-hidden rounded-[2.1rem] bg-white">
          {/* Map */}
          <div className="map-grid absolute inset-0">
            <svg className="absolute inset-0 h-full w-full" viewBox="0 0 270 580" preserveAspectRatio="none" aria-hidden="true">
              <path d="M-10 210 C 80 190, 160 260, 290 220" stroke="#ffffff" strokeWidth="14" fill="none" />
              <path d="M120 -10 C 110 150, 170 300, 140 600" stroke="#ffffff" strokeWidth="12" fill="none" />
              <path d="M-10 420 C 90 400, 200 450, 290 400" stroke="#ffffff" strokeWidth="10" fill="none" />
              <path d="M0 520 Q 140 470 270 540 L270 580 L0 580Z" fill="#bfe8f0" />
              <motion.path
                d="M135 300 C 120 260, 90 220, 76 175"
                stroke="#0f766e"
                strokeWidth="4"
                strokeDasharray="6 6"
                fill="none"
                initial={{ pathLength: 0 }}
                animate={{ pathLength: 1 }}
                transition={{ duration: 1.6, delay: 0.6, repeat: reduce ? 0 : Infinity, repeatDelay: 2.4 }}
              />
            </svg>
            {pins.map((p, i) => (
              <span key={p.label} className="absolute" style={{ left: p.x, top: p.y }}>
                <span className={`absolute -left-3 -top-3 h-6 w-6 rounded-full ${p.color} opacity-40 motion-safe:animate-pulse-ring`} style={{ animationDelay: `${i * 0.4}s` }} />
                <span className={`relative block h-3.5 w-3.5 -translate-x-1/2 -translate-y-1/2 rounded-full border-2 border-white ${p.color} shadow`} />
              </span>
            ))}
            {/* You */}
            <span className="absolute left-1/2 top-[52%]">
              <span className="absolute -left-5 -top-5 h-10 w-10 rounded-full bg-blue-500/20 motion-safe:animate-pulse-ring" />
              <span className="relative block h-4 w-4 -translate-x-1/2 -translate-y-1/2 rounded-full border-[3px] border-white bg-blue-500 shadow-lg" />
            </span>
          </div>

          {/* Search */}
          <div className="absolute inset-x-3 top-9 flex items-center gap-2 rounded-2xl bg-white/95 px-3 py-2.5 text-xs text-slate-500 shadow-md">
            <Search className="h-4 w-4 text-primary" aria-hidden="true" />
            What do you need?
          </div>
          <div className="absolute inset-x-3 top-[5.2rem] flex flex-wrap gap-1.5">
            {["5 min", "Open now", "Verified"].map((c, i) => (
              <span key={c} className={`rounded-full px-2.5 py-1 text-xs font-semibold shadow-sm ${i === 0 ? "bg-primary text-white" : "bg-white text-ink"}`}>
                {c}
              </span>
            ))}
          </div>

          {/* Facility card */}
          <div className="absolute inset-x-3 bottom-4">
            <motion.div
              key={card.name}
              initial={reduce ? false : { y: 20, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              transition={{ type: "spring", stiffness: 260, damping: 24 }}
              className="rounded-2xl bg-white p-3.5 shadow-xl"
            >
              <div className="flex items-start justify-between gap-2">
                <div className="min-w-0">
                  <p className="flex items-center gap-1 text-sm font-bold text-ink">
                    {card.name}
                    <BadgeCheck className="h-4 w-4 text-primary" aria-hidden="true" />
                  </p>
                  <p className="mt-0.5 flex flex-wrap items-center gap-1 text-xs text-slate-500">
                    <Footprints className="h-3.5 w-3.5" aria-hidden="true" /> {card.meta} · <span className="text-primary">{card.status}</span>
                  </p>
                </div>
              </div>
              <div className="mt-3 grid grid-cols-2 gap-2">
                <span className="rounded-xl bg-mint py-2 text-center text-xs font-semibold text-primary-dark">Directions</span>
                <span className="rounded-xl bg-primary py-2 text-center text-xs font-semibold text-white">Call</span>
              </div>
            </motion.div>
          </div>
        </div>
      </div>

      {/* Floating label */}
      <motion.div
        initial={reduce ? false : { opacity: 0, x: -30 }}
        animate={{ opacity: 1, x: 0 }}
        transition={{ delay: 0.8 }}
        className="absolute -left-4 top-28 hidden items-center gap-2 rounded-2xl bg-white px-3 py-2 text-sm font-semibold shadow-xl sm:flex"
      >
        <span className="grid h-8 w-8 place-items-center rounded-xl bg-mint text-base">💊</span>
        <span>
          Pharmacy, <span className="text-primary">4 min walk</span>
        </span>
      </motion.div>

      {/* Video call card */}
      <motion.div
        initial={reduce ? false : { opacity: 0, x: 30, y: 20 }}
        animate={{ opacity: 1, x: 0, y: 0 }}
        transition={{ delay: 1.1 }}
        className="absolute right-0 top-36 w-36 overflow-hidden sm:top-auto sm:bottom-24 rounded-2xl bg-ink text-white shadow-2xl min-[380px]:w-40 sm:-right-10 sm:w-44"
      >
        <div className="relative h-24 sm:h-28">
          <Image src={images.doctorVideo} alt="Doctor on a video consultation" fill sizes="(min-width: 640px) 176px, 160px" className="object-cover object-top" />
          <span className="absolute left-2 top-2 flex items-center gap-1 rounded-full bg-black/50 px-2 py-0.5 text-xs font-semibold">
            <span className="h-1.5 w-1.5 rounded-full bg-red-500 motion-safe:animate-pulse" /> {mm}:{ss}
          </span>
          <span className="absolute bottom-2 right-2 h-10 w-8 rounded-md border border-white/40 bg-gradient-to-b from-slate-500 to-slate-700" />
        </div>
        <div className="p-2.5">
          <p className="text-xs font-bold">Dr. Adaeze O.</p>
          <p className="text-xs leading-tight text-white/60">GP · Verified</p>
          <div className="mt-2 flex justify-center gap-2">
            <span className="grid h-7 w-7 place-items-center rounded-full bg-white/15"><Mic className="h-3.5 w-3.5" aria-hidden="true" /></span>
            <span className="grid h-7 w-7 place-items-center rounded-full bg-white/15"><Video className="h-3.5 w-3.5" aria-hidden="true" /></span>
            <span className="grid h-7 w-7 place-items-center rounded-full bg-coral"><PhoneOff className="h-3.5 w-3.5" aria-hidden="true" /></span>
          </div>
        </div>
      </motion.div>
    </div>
  );
}

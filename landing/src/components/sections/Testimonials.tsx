"use client";

import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import { ChevronLeft, ChevronRight, Quote } from "lucide-react";
import Image from "next/image";
import { useEffect, useState } from "react";
import { testimonials } from "@/data/content";
import { SectionHeading } from "@/components/ui/SectionHeading";

export function Testimonials() {
  const [i, setI] = useState(0);
  const [dir, setDir] = useState(1);
  const [paused, setPaused] = useState(false);
  const reduce = useReducedMotion();
  const n = testimonials.length;

  const go = (d: number) => {
    setDir(d);
    setI((v) => (v + d + n) % n);
  };

  useEffect(() => {
    if (paused || reduce) return;
    const t = setTimeout(() => {
      setDir(1);
      setI((v) => (v + 1) % n);
    }, 5500);
    return () => clearTimeout(t);
  }, [i, paused, reduce, n]);

  const t = testimonials[i];

  return (
    <section id="testimonials" aria-labelledby="testi-title" className="py-16 sm:py-24">
      <div className="mx-auto max-w-4xl px-4 sm:px-6 lg:px-8">
        <SectionHeading id="testi-title" eyebrow="Testimonials" title="Real moments, faster care" />
        <div
          className="relative mt-12"
          onMouseEnter={() => setPaused(true)}
          onMouseLeave={() => setPaused(false)}
          onFocus={() => setPaused(true)}
          onBlur={() => setPaused(false)}
          role="region"
          aria-roledescription="carousel"
          aria-label="Testimonials"
        >
          <div className="relative min-h-[300px] overflow-hidden rounded-[2rem] bg-white p-6 shadow-xl shadow-primary/5 ring-1 ring-slate-100 sm:p-12">
            <Quote className="absolute right-5 top-5 h-12 w-12 text-mint sm:right-8 sm:top-8 sm:h-16 sm:w-16" aria-hidden="true" />
            <AnimatePresence mode="wait" custom={dir}>
              <motion.figure
                key={i}
                custom={dir}
                initial={{ opacity: 0, x: dir * 40 }}
                animate={{ opacity: 1, x: 0 }}
                exit={{ opacity: 0, x: dir * -40 }}
                transition={{ duration: 0.35 }}
                aria-roledescription="slide"
                aria-label={`${i + 1} of ${n}`}
              >
                <blockquote className="relative break-words pr-12 text-xl sm:pr-16 font-bold leading-snug tracking-tight min-[400px]:text-2xl sm:text-3xl">
                  &ldquo;{t.quote}&rdquo;
                </blockquote>
                <figcaption className="mt-8 flex items-center gap-4">
                  <Image src={t.avatar} alt="" width={56} height={56} className="h-14 w-14 rounded-full object-cover ring-4 ring-mint" />
                  <div>
                    <p className="font-bold">{t.name}</p>
                    <p className="text-sm text-slate-500">
                      {t.role} · {t.place}
                    </p>
                  </div>
                </figcaption>
              </motion.figure>
            </AnimatePresence>
          </div>
          <div className="mt-6 flex items-center justify-between">
            <div className="flex">
              {testimonials.map((x, k) => (
                <button
                  key={x.name}
                  type="button"
                  aria-label={`Show testimonial ${k + 1}`}
                  aria-current={k === i}
                  onClick={() => {
                    setDir(k > i ? 1 : -1);
                    setI(k);
                  }}
                  className="group grid h-11 min-w-11 place-items-center px-1"
                >
                  <span className={`block h-2.5 rounded-full transition-all ${k === i ? "w-8 bg-primary" : "w-2.5 bg-slate-300 group-hover:bg-slate-400"}`} />
                </button>
              ))}
            </div>
            <div className="flex gap-2">
              <button type="button" onClick={() => go(-1)} aria-label="Previous testimonial" className="grid h-11 w-11 place-items-center rounded-full bg-white ring-1 ring-slate-200 transition hover:ring-primary">
                <ChevronLeft className="h-5 w-5" />
              </button>
              <button type="button" onClick={() => go(1)} aria-label="Next testimonial" className="grid h-11 w-11 place-items-center rounded-full bg-primary text-white transition hover:bg-primary-dark">
                <ChevronRight className="h-5 w-5" />
              </button>
            </div>
          </div>
          <p className="mt-4 text-center text-xs text-slate-400">Placeholder testimonials from pilot research personas.</p>
        </div>
      </div>
    </section>
  );
}

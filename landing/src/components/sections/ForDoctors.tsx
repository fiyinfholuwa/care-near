"use client";

import { ArrowRight, CalendarClock, FileSignature, Wallet } from "lucide-react";
import Image from "next/image";
import { useState } from "react";
import { forDoctors } from "@/data/content";
import { images } from "@/data/images";
import { Reveal } from "@/components/ui/Reveal";
import { useDownload } from "@/components/ui/DownloadProvider";

const perkIcons = [Wallet, CalendarClock, FileSignature];
const COMMISSION = 0.15;
const naira = (n: number) => `₦${Math.round(n).toLocaleString("en-NG")}`;

export function ForDoctors() {
  const { open } = useDownload();
  const [fee, setFee] = useState(10000);
  const [perWeek, setPerWeek] = useState(15);
  const gross = fee * perWeek;
  const commission = gross * COMMISSION;
  const net = gross - commission;

  return (
    <section id="for-doctors" aria-labelledby="fordoc-title" className="relative overflow-hidden bg-ink py-16 sm:py-24 text-white">
      <div aria-hidden="true" className="absolute -right-40 top-0 h-[480px] w-[480px] rounded-full bg-primary/40 blur-3xl" />
      <div className="relative mx-auto grid max-w-7xl grid-cols-1 items-center gap-14 px-4 sm:px-6 lg:grid-cols-2 lg:px-8">
        <div className="min-w-0">
          <Reveal>
            <p className="mb-3 text-sm font-semibold uppercase tracking-[0.18em] text-mint">For doctors</p>
            <h2 id="fordoc-title" className="text-3xl font-extrabold tracking-tight sm:text-4xl">{forDoctors.title}</h2>
            <p className="mt-4 text-lg leading-relaxed text-white/75">{forDoctors.body}</p>
          </Reveal>
          <div className="mt-8 grid grid-cols-1 gap-3 sm:grid-cols-3">
            {forDoctors.perks.map((p, i) => {
              const Icon = perkIcons[i];
              return (
                <Reveal key={p.label} delay={i * 0.08}>
                  <div className="h-full rounded-2xl bg-white/5 p-4 ring-1 ring-white/10">
                    <Icon className="h-5 w-5 text-accent" aria-hidden="true" />
                    <p className="mt-3 font-semibold">{p.label}</p>
                    <p className="text-sm text-white/60">{p.detail}</p>
                  </div>
                </Reveal>
              );
            })}
          </div>

          <Reveal delay={0.15}>
            <div className="mt-8 rounded-3xl bg-white p-5 text-ink sm:p-6">
              <p className="font-bold">Earnings estimator</p>
              <div className="mt-4 space-y-5">
                <div>
                  <label htmlFor="fee" className="flex flex-wrap justify-between gap-x-2 text-sm font-medium">
                    <span>Consultation fee</span>
                    <span className="font-bold text-primary">{naira(fee)}</span>
                  </label>
                  <input id="fee" type="range" min={3000} max={30000} step={500} value={fee} onChange={(e) => setFee(Number(e.target.value))} className="mt-1 h-11 w-full cursor-pointer accent-primary" />
                </div>
                <div>
                  <label htmlFor="perweek" className="flex flex-wrap justify-between gap-x-2 text-sm font-medium">
                    <span>Consults per week</span>
                    <span className="font-bold text-primary">{perWeek}</span>
                  </label>
                  <input id="perweek" type="range" min={1} max={60} value={perWeek} onChange={(e) => setPerWeek(Number(e.target.value))} className="mt-1 h-11 w-full cursor-pointer accent-primary" />
                </div>
              </div>
              <dl className="mt-5 grid grid-cols-1 gap-2 rounded-2xl bg-bg p-4 sm:grid-cols-3 sm:text-center">
                <div className="flex items-baseline justify-between gap-2 sm:block">
                  <dt className="text-xs text-slate-500">Fees</dt>
                  <dd className="font-bold">{naira(gross)}</dd>
                </div>
                <div className="flex items-baseline justify-between gap-2 sm:block">
                  <dt className="text-xs text-slate-500">Commission (15%)</dt>
                  <dd className="font-bold text-coral">−{naira(commission)}</dd>
                </div>
                <div className="flex items-baseline justify-between gap-2 sm:block">
                  <dt className="text-xs text-slate-500">You earn / week</dt>
                  <dd className="font-extrabold text-primary">{naira(net)}</dd>
                </div>
              </dl>
              <p className="mt-2 text-xs text-slate-400">Illustrative. Commission rate is set per market.</p>
            </div>
          </Reveal>

          <button
            type="button"
            onClick={open}
            aria-haspopup="dialog"
            className="group mt-8 inline-flex items-center gap-2 rounded-full bg-accent px-7 py-4 font-semibold text-ink transition hover:-translate-y-0.5 hover:bg-mint"
          >
            {forDoctors.cta}
            <ArrowRight className="h-5 w-5 transition group-hover:translate-x-1" aria-hidden="true" />
          </button>
        </div>
        <Reveal delay={0.1} className="min-w-0">
          <div className="relative">
            <div className="relative aspect-[4/5] overflow-hidden rounded-[2rem]">
              <Image src={images.doctorsTeam} alt="Doctors reviewing a patient's scan together" fill sizes="(min-width: 1024px) 45vw, 100vw" className="object-cover" />
            </div>
            <div className="absolute bottom-6 left-3 rounded-2xl bg-white p-4 text-ink shadow-2xl sm:-left-10 sm:bottom-10">
              <p className="text-xs font-semibold text-slate-500">Payout sent</p>
              <p className="text-2xl font-extrabold text-primary">{naira(net)}</p>
              <p className="text-xs text-slate-500">Arrives within 72 hours</p>
            </div>
          </div>
        </Reveal>
      </div>
    </section>
  );
}

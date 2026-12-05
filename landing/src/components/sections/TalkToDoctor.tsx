"use client";

import { AnimatePresence, motion } from "framer-motion";
import { Check, MessageCircle, Phone, Signal, SignalLow, SignalMedium, Video } from "lucide-react";
import Image from "next/image";
import { useState } from "react";
import { talkToDoctor } from "@/data/content";
import { images } from "@/data/images";
import { Reveal } from "@/components/ui/Reveal";

const networks = [
  { id: "strong", label: "Strong 4G", icon: Signal, mode: "video", kbps: "1.2 Mbps" },
  { id: "weak", label: "Weak 3G", icon: SignalMedium, mode: "audio", kbps: "180 kbps" },
  { id: "poor", label: "Very poor", icon: SignalLow, mode: "chat", kbps: "30 kbps" },
] as const;

const modeMeta = {
  video: { icon: Video, label: "Video call", note: "HD video with adaptive bitrate." },
  audio: { icon: Phone, label: "Audio call", note: "Bandwidth dropped below 300 kbps. Switched to audio automatically." },
  chat: { icon: MessageCircle, label: "Chat", note: "Call couldn't hold. Your consult continues in chat, nothing lost." },
} as const;

export function TalkToDoctor() {
  const [net, setNet] = useState<(typeof networks)[number]["id"]>("strong");
  const current = networks.find((n) => n.id === net)!;
  const mode = modeMeta[current.mode];
  const ModeIcon = mode.icon;

  return (
    <section id="doctors" aria-labelledby="doctor-title" className="py-16 sm:py-24">
      <div className="mx-auto grid max-w-7xl grid-cols-1 items-center gap-14 px-4 sm:px-6 lg:grid-cols-2 lg:px-8">
        <Reveal className="order-2 min-w-0 lg:order-1">
          <div className="relative">
            <div className="relative aspect-[4/5] overflow-hidden rounded-[2rem] bg-ink shadow-2xl">
              <AnimatePresence mode="wait">
                {current.mode === "video" ? (
                  <motion.div key="video" className="absolute inset-0" initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }}>
                    <Image src={images.doctorPortrait} alt="A verified doctor on a CareNear video consultation" fill sizes="(min-width: 1024px) 45vw, 100vw" className="object-cover object-top" />
                  </motion.div>
                ) : current.mode === "audio" ? (
                  <motion.div key="audio" className="absolute inset-0 grid place-items-center bg-gradient-to-br from-primary-dark to-ink" initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }}>
                    <div className="text-center text-white">
                      <div className="relative mx-auto h-28 w-28">
                        <span className="absolute inset-0 rounded-full bg-accent/40 motion-safe:animate-pulse-ring" />
                        <Image src={images.doctorVideo} alt="" fill sizes="112px" className="rounded-full object-cover object-top" />
                      </div>
                      <p className="mt-6 text-xl font-bold">Dr. Adaeze O.</p>
                      <div className="mt-3 flex h-8 items-end justify-center gap-1" aria-hidden="true">
                        {[0, 1, 2, 3, 4, 5, 6].map((i) => (
                          <motion.span key={i} className="w-1.5 rounded-full bg-accent" animate={{ height: [8, 28, 12, 22, 8] }} transition={{ duration: 1.2, repeat: Infinity, delay: i * 0.1 }} />
                        ))}
                      </div>
                    </div>
                  </motion.div>
                ) : (
                  <motion.div key="chat" className="absolute inset-0 space-y-3 bg-bg p-6 pt-20" initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }}>
                    <p className="ml-auto w-fit max-w-[80%] rounded-2xl rounded-br-sm bg-primary px-4 py-3 text-sm text-white">The fever started two days ago, around 38.5°C.</p>
                    <p className="w-fit max-w-[80%] rounded-2xl rounded-bl-sm bg-white px-4 py-3 text-sm shadow-sm">Thanks. Any cough, rash or stiff neck?</p>
                    <p className="ml-auto w-fit max-w-[80%] rounded-2xl rounded-br-sm bg-primary px-4 py-3 text-sm text-white">No, just headache and tiredness.</p>
                    <p className="flex w-fit items-center gap-1 rounded-2xl bg-white px-4 py-3 shadow-sm" aria-label="Doctor is typing">
                      {[0, 1, 2].map((i) => (
                        <motion.span key={i} className="h-2 w-2 rounded-full bg-slate-400" animate={{ y: [0, -4, 0] }} transition={{ duration: 0.8, repeat: Infinity, delay: i * 0.15 }} />
                      ))}
                    </p>
                  </motion.div>
                )}
              </AnimatePresence>
              <div className="absolute inset-x-3 top-3 flex items-center justify-between gap-2 rounded-2xl bg-black/40 px-4 py-2.5 text-sm font-semibold text-white backdrop-blur">
                <span className="flex items-center gap-2">
                  <ModeIcon className="h-4 w-4" aria-hidden="true" /> {mode.label}
                </span>
                <span className="text-xs text-white/70">{current.kbps}</span>
              </div>
            </div>
            <div className="absolute -bottom-6 left-3 right-3 rounded-2xl bg-white p-4 shadow-xl sm:left-8 sm:right-8" role="status" aria-live="polite">
              <p className="text-sm font-medium text-slate-700">{mode.note}</p>
            </div>
          </div>
          <div className="mt-12 flex flex-wrap justify-center gap-2" role="radiogroup" aria-label="Simulate network quality">
            {networks.map((n) => {
              const Icon = n.icon;
              return (
                <button
                  key={n.id}
                  type="button"
                  role="radio"
                  aria-checked={net === n.id}
                  onClick={() => setNet(n.id)}
                  className={`flex min-h-11 items-center gap-2 rounded-full px-4 py-2 text-sm font-semibold transition ${
                    net === n.id ? "bg-ink text-white" : "bg-white text-slate-600 ring-1 ring-slate-200 hover:ring-primary"
                  }`}
                >
                  <Icon className="h-4 w-4" aria-hidden="true" /> {n.label}
                </button>
              );
            })}
          </div>
          <p className="mt-2 text-center text-xs text-slate-500">Try it: change the network and watch the consult adapt.</p>
        </Reveal>

        <div className="order-1 min-w-0 lg:order-2">
          <Reveal>
            <p className="mb-3 text-sm font-semibold uppercase tracking-[0.18em] text-primary">Talk to a doctor</p>
            <h2 id="doctor-title" className="text-3xl font-extrabold tracking-tight sm:text-4xl">{talkToDoctor.title}</h2>
            <p className="mt-4 text-lg leading-relaxed text-slate-600">{talkToDoctor.body}</p>
          </Reveal>
          <ul className="mt-8 grid grid-cols-1 gap-3 sm:grid-cols-2">
            {talkToDoctor.bullets.map((b, i) => (
              <Reveal key={b} delay={i * 0.06}>
                <li className="flex h-full items-center gap-3 rounded-2xl bg-white p-4 font-medium shadow-sm ring-1 ring-slate-100">
                  <span className="grid h-7 w-7 shrink-0 place-items-center rounded-full bg-primary text-white">
                    <Check className="h-4 w-4" aria-hidden="true" />
                  </span>
                  {b}
                </li>
              </Reveal>
            ))}
          </ul>
        </div>
      </div>
    </section>
  );
}

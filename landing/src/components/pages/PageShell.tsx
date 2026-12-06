import type { ReactNode } from "react";
import { Navbar } from "@/components/sections/Navbar";
import { Footer } from "@/components/sections/Footer";

/** Header band + content used by every secondary page (legal, about, contact…). */
export function PageShell({
  eyebrow,
  title,
  intro,
  children,
}: {
  eyebrow?: string;
  title: string;
  intro?: ReactNode;
  children: ReactNode;
}) {
  return (
    <>
      <Navbar />
      <main id="main">
        <header className="relative overflow-hidden bg-gradient-to-b from-mint/70 to-white pb-12 pt-32 sm:pb-16 sm:pt-40">
          <div aria-hidden="true" className="absolute -right-24 -top-24 h-72 w-72 rounded-full bg-accent/20 blur-3xl" />
          <div className="relative mx-auto max-w-4xl px-4 sm:px-6 lg:px-8">
            {eyebrow && <p className="text-sm font-semibold uppercase tracking-wider text-primary">{eyebrow}</p>}
            <h1 className="mt-2 text-3xl font-extrabold tracking-tight text-ink sm:text-5xl">{title}</h1>
            {intro && <div className="mt-4 max-w-2xl text-base leading-relaxed text-slate-600 sm:text-lg">{intro}</div>}
          </div>
        </header>
        <div className="mx-auto max-w-4xl px-4 pb-20 sm:px-6 lg:px-8">{children}</div>
      </main>
      <Footer />
    </>
  );
}

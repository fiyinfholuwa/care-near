"use client";

import { AnimatePresence, motion } from "framer-motion";
import { Menu, X } from "lucide-react";
import Link from "next/link";
import { useEffect, useState } from "react";
import { navLinks } from "@/data/content";
import { useDownload } from "@/components/ui/DownloadProvider";

export function Logo({ invert = false }: { invert?: boolean }) {
  return (
    <Link href="/#top" className="flex min-h-11 items-center gap-2" aria-label="CareNear home">
      <span className="grid h-9 w-9 place-items-center rounded-xl bg-gradient-to-br from-primary to-accent text-white shadow-md shadow-primary/30">
        <svg viewBox="0 0 64 64" className="h-6 w-6" aria-hidden="true">
          <path d="M32 10c-8.8 0-16 6.9-16 15.5C16 36.8 32 54 32 54s16-17.2 16-28.5C48 16.9 40.8 10 32 10z" fill="#fff" />
          <path d="M29 18h6v6h6v6h-6v6h-6v-6h-6v-6h6z" fill="#0F766E" />
        </svg>
      </span>
      <span className={`text-xl font-extrabold tracking-tight ${invert ? "text-white" : "text-ink"}`}>
        Care<span className={invert ? "text-mint" : "text-primary"}>Near</span>
      </span>
    </Link>
  );
}

export function Navbar() {
  const { open } = useDownload();
  const [scrolled, setScrolled] = useState(false);
  const [menuOpen, setMenuOpen] = useState(false);
  const [active, setActive] = useState<string>("");

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 12);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  // Arriving from another page at /#section: images and reveal animations
  // above the target change height after the browser's first jump, so
  // re-align once layout settles.
  useEffect(() => {
    const id = decodeURIComponent(window.location.hash.slice(1));
    if (!id) return;
    const target = document.getElementById(id);
    if (!target) return;
    const align = () => target.scrollIntoView({ block: "start" });
    // Re-align whenever the page above the target changes size, for 2.5 s,
    // unless the visitor starts scrolling themselves.
    const ro = new ResizeObserver(align);
    ro.observe(document.body);
    const t = window.setTimeout(() => ro.disconnect(), 2500);
    const stop = () => {
      ro.disconnect();
      clearTimeout(t);
    };
    align();
    window.addEventListener("wheel", stop, { once: true, passive: true });
    window.addEventListener("touchstart", stop, { once: true, passive: true });
    window.addEventListener("keydown", stop, { once: true });
    return () => {
      stop();
      window.removeEventListener("wheel", stop);
      window.removeEventListener("touchstart", stop);
      window.removeEventListener("keydown", stop);
    };
  }, []);

  useEffect(() => {
    const ids = navLinks.map((l) => l.href.split("#")[1]);
    const observer = new IntersectionObserver(
      (entries) => {
        entries.forEach((e) => {
          if (e.isIntersecting) setActive(e.target.id);
        });
      },
      { rootMargin: "-45% 0px -50% 0px" },
    );
    ids.forEach((id) => {
      const el = document.getElementById(id);
      if (el) observer.observe(el);
    });
    return () => observer.disconnect();
  }, []);

  return (
    <header
      className={`fixed inset-x-0 top-0 z-50 transition-all duration-300 ${
        scrolled ? "bg-white/85 shadow-[0_1px_0_rgba(15,23,42,0.06)] backdrop-blur-lg" : "bg-transparent"
      }`}
    >
      <nav aria-label="Main" className="mx-auto flex h-16 max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
        <Logo />
        <ul className="hidden items-center gap-1 lg:flex">
          {navLinks.map((l) => {
            const isActive = active === l.href.split("#")[1];
            return (
              <li key={l.href}>
                <a
                  href={l.href}
                  aria-current={isActive ? "true" : undefined}
                  className={`relative rounded-full px-3 py-2 text-sm font-medium transition ${
                    isActive ? "text-primary" : "text-slate-600 hover:text-ink"
                  }`}
                >
                  {isActive && (
                    <motion.span layoutId="nav-pill" className="absolute inset-0 -z-10 rounded-full bg-mint" />
                  )}
                  {l.label}
                </a>
              </li>
            );
          })}
        </ul>
        <div className="hidden items-center gap-2 lg:flex">
          <button
            type="button"
            onClick={open}
            aria-haspopup="dialog"
            className="rounded-full bg-primary px-5 py-2.5 text-sm font-semibold text-white shadow-lg shadow-primary/25 transition hover:-translate-y-0.5 hover:bg-primary-dark"
          >
            Get the app
          </button>
        </div>
        <button
          type="button"
          className="grid h-11 w-11 place-items-center rounded-lg text-ink lg:hidden"
          aria-label={menuOpen ? "Close menu" : "Open menu"}
          aria-expanded={menuOpen}
          aria-controls="mobile-menu"
          onClick={() => setMenuOpen((v) => !v)}
        >
          {menuOpen ? <X className="h-6 w-6" /> : <Menu className="h-6 w-6" />}
        </button>
      </nav>

      <AnimatePresence>
        {menuOpen && (
          <motion.div
            id="mobile-menu"
            initial={{ height: 0, opacity: 0 }}
            animate={{ height: "auto", opacity: 1 }}
            exit={{ height: 0, opacity: 0 }}
            className="overflow-hidden border-t border-slate-100 bg-white lg:hidden"
          >
            <ul className="space-y-1 px-4 py-4">
              {navLinks.map((l) => (
                <li key={l.href}>
                  <a
                    href={l.href}
                    onClick={() => setMenuOpen(false)}
                    className="block rounded-xl px-4 py-3 text-base font-medium text-ink hover:bg-mint"
                  >
                    {l.label}
                  </a>
                </li>
              ))}
              <li className="grid pt-2">
                <button
                  type="button"
                  onClick={() => {
                    setMenuOpen(false);
                    open();
                  }}
                  className="rounded-xl bg-primary px-4 py-3 font-semibold text-white"
                >
                  Get the app
                </button>
              </li>
            </ul>
          </motion.div>
        )}
      </AnimatePresence>
    </header>
  );
}

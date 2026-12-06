import { AlertTriangle, Mail, MessageCircle } from "lucide-react";
import { disclaimer, footerLinks } from "@/data/content";
import { siteConfig } from "@/config/site";
import { Logo } from "./Navbar";
import { CookieSettingsButton } from "@/components/consent/CookieConsent";

const socials = [
  { label: "X (Twitter)", href: "https://x.com", path: "M18.9 2H22l-7.6 8.7L23 22h-6.8l-5.3-6.9L4.8 22H1.7l8.1-9.3L1 2h7l4.8 6.3L18.9 2zm-1.2 18h1.9L7.4 3.9H5.4L17.7 20z" },
  { label: "Instagram", href: "https://instagram.com", path: "M12 7a5 5 0 100 10 5 5 0 000-10zm0 8.2a3.2 3.2 0 110-6.4 3.2 3.2 0 010 6.4zM17.3 5.5a1.2 1.2 0 100 2.4 1.2 1.2 0 000-2.4zM12 2c-2.7 0-3 0-4.1.1C4.3 2.2 2.2 4.3 2.1 7.9 2 9 2 9.3 2 12s0 3 .1 4.1c.1 3.6 2.2 5.7 5.8 5.8 1.1.1 1.4.1 4.1.1s3 0 4.1-.1c3.6-.1 5.7-2.2 5.8-5.8.1-1.1.1-1.4.1-4.1s0-3-.1-4.1c-.1-3.6-2.2-5.7-5.8-5.8C15 2 14.7 2 12 2z" },
  { label: "LinkedIn", href: "https://linkedin.com", path: "M4.98 3.5a2.5 2.5 0 11-.02 5 2.5 2.5 0 01.02-5zM3 9h4v12H3zM9 9h3.8v1.7h.1c.5-1 1.8-2 3.8-2 4 0 4.8 2.6 4.8 6.1V21h-4v-5.5c0-1.3 0-3-1.8-3s-2.1 1.4-2.1 2.9V21H9z" },
];

export function Footer() {
  return (
    <footer className="bg-ink text-white" aria-labelledby="footer-heading">
      <h2 id="footer-heading" className="sr-only">Footer</h2>
      <div className="mx-auto max-w-7xl px-4 py-16 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 gap-10 lg:grid-cols-[1.2fr_2fr]">
          <div className="min-w-0">
            <Logo invert />
            <p className="mt-4 max-w-sm text-sm text-white/60">{siteConfig.tagline} Talk to a verified doctor and find the nearest open pharmacy, hospital, lab or clinic.</p>
            <div className="mt-6 space-y-2 text-sm text-white/70">
              <a href={`mailto:${siteConfig.supportEmail}`} className="flex min-h-11 items-center gap-2 break-all hover:text-white">
                <Mail className="h-4 w-4" aria-hidden="true" /> {siteConfig.supportEmail}
              </a>
              <p className="flex flex-wrap items-center gap-2">
                <MessageCircle className="h-4 w-4" aria-hidden="true" /> WhatsApp support: {siteConfig.whatsapp}
              </p>
            </div>
          </div>
          <nav aria-label="Footer" className="min-w-0">
            <ul className="grid grid-cols-2 gap-x-4 gap-y-1 text-sm sm:grid-cols-3">
              {footerLinks.map((l) => (
                <li key={l.label}>
                  <a href={l.href} className="inline-flex min-h-11 min-w-11 items-center text-white/70 transition hover:text-white">
                    {l.label}
                  </a>
                </li>
              ))}
              <li>
                <CookieSettingsButton className="inline-flex min-h-11 items-center text-left text-white/70 transition hover:text-white" />
              </li>
            </ul>
            <ul className="mt-8 flex gap-3" aria-label="Social links">
              {socials.map((s) => (
                <li key={s.label}>
                  <a href={s.href} target="_blank" rel="noopener noreferrer" aria-label={s.label} className="grid h-11 w-11 place-items-center rounded-full bg-white/10 transition hover:bg-primary">
                    <svg viewBox="0 0 24 24" className="h-4 w-4 fill-current" aria-hidden="true">
                      <path d={s.path} />
                    </svg>
                  </a>
                </li>
              ))}
            </ul>
          </nav>
        </div>
        <div className="mt-12 flex flex-col gap-4 border-t border-white/10 pt-8 text-sm sm:flex-row sm:items-center sm:justify-between">
          <p className="flex items-start gap-2 font-medium text-coral">
            <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
            Disclaimer: {disclaimer} In an emergency, call {siteConfig.emergencyNumber}.
          </p>
          <p className="text-white/50">© {siteConfig.name}. All rights reserved.</p>
        </div>
      </div>
    </footer>
  );
}

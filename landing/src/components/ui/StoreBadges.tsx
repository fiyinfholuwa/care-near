import { siteConfig } from "@/config/site";

function AppleGlyph() {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true" className="h-6 w-6 fill-current">
      <path d="M16.37 12.6c-.02-2.2 1.8-3.26 1.88-3.31-1.03-1.5-2.62-1.7-3.18-1.73-1.35-.14-2.64.8-3.33.8-.69 0-1.74-.78-2.87-.76-1.47.02-2.83.86-3.6 2.18-1.53 2.66-.39 6.6 1.1 8.76.73 1.06 1.6 2.24 2.73 2.2 1.1-.04 1.51-.7 2.84-.7 1.32 0 1.7.7 2.86.68 1.18-.02 1.93-1.07 2.65-2.13.84-1.22 1.18-2.41 1.2-2.47-.03-.01-2.3-.88-2.32-3.5zM14.2 6.13c.6-.73 1.01-1.75.9-2.76-.87.04-1.92.58-2.55 1.31-.56.65-1.05 1.69-.92 2.68.97.08 1.96-.49 2.57-1.23z" />
    </svg>
  );
}

function PlayGlyph() {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true" className="h-6 w-6">
      <path d="M4 2.6v18.8c0 .3.3.5.6.4L14 12 4.6 2.2c-.3-.1-.6.1-.6.4z" fill="#34d399" />
      <path d="M14 12l3.2-3.2L5.3 2.1c-.2-.1-.4-.1-.6 0L14 12z" fill="#60a5fa" />
      <path d="M14 12l-9.3 9.9c.2.1.4.1.6 0l11.9-6.7L14 12z" fill="#f87171" />
      <path d="M17.2 8.8L14 12l3.2 3.2 3.5-2c.6-.4.6-1.3 0-1.6l-3.5-2.8z" fill="#fbbf24" />
    </svg>
  );
}

interface BadgeProps {
  variant?: "dark" | "light";
}

export function StoreBadges({ variant = "dark" }: BadgeProps) {
  const base =
    "group inline-flex items-center gap-3 rounded-xl px-4 py-2.5 transition hover:-translate-y-0.5 hover:shadow-lg";
  const tone = variant === "dark" ? "bg-ink text-white hover:bg-black" : "bg-white text-ink ring-1 ring-slate-200";
  return (
    <div className="flex flex-wrap gap-3">
      <a href={siteConfig.appStoreUrl} target="_blank" rel="noopener noreferrer" className={`${base} ${tone}`}>
        <AppleGlyph />
        <span className="text-left leading-tight">
          <span className="block text-xs opacity-70">Download on the</span>
          <span className="block text-base font-semibold">App Store</span>
        </span>
      </a>
      <a href={siteConfig.playStoreUrl} target="_blank" rel="noopener noreferrer" className={`${base} ${tone}`}>
        <PlayGlyph />
        <span className="text-left leading-tight">
          <span className="block text-xs opacity-70">Get it on</span>
          <span className="block text-base font-semibold">Google Play</span>
        </span>
      </a>
    </div>
  );
}

import { QrCode } from "lucide-react";
import { finalCta } from "@/data/content";
import { Reveal } from "@/components/ui/Reveal";
import { StoreBadges } from "@/components/ui/StoreBadges";
import { DownloadButton } from "@/components/ui/DownloadButton";
import { WaitlistForm } from "@/components/ui/WaitlistForm";

export function FinalCta() {
  return (
    <section id="download" aria-labelledby="cta-title" className="px-4 pb-16 sm:px-6 sm:pb-24 lg:px-8">
      <Reveal>
        <div className="relative mx-auto max-w-6xl overflow-hidden rounded-[2rem] bg-gradient-to-br from-primary via-primary-dark to-ink px-5 py-12 text-white sm:px-14 sm:py-16">
          <div aria-hidden="true" className="absolute -right-24 -top-24 h-80 w-80 rounded-full bg-accent/40 blur-3xl" />
          <div aria-hidden="true" className="absolute -bottom-32 -left-20 h-80 w-80 rounded-full bg-mint/20 blur-3xl" />
          <div className="relative grid grid-cols-1 items-center gap-10 lg:grid-cols-[1.3fr_1fr]">
            <div className="min-w-0">
              <h2 id="cta-title" className="text-[1.75rem] font-extrabold leading-tight tracking-tight break-words sm:text-5xl">{finalCta.headline}</h2>
              <p className="mt-4 text-lg text-white/80">{finalCta.body}</p>
              <div className="mt-8">
                <StoreBadges variant="light" />
              </div>
              <DownloadButton className="mt-3 inline-flex min-h-11 items-center gap-2 text-sm font-semibold text-mint underline-offset-4 hover:underline">
                <QrCode className="h-4 w-4" aria-hidden="true" /> Scan a QR code instead
              </DownloadButton>
            </div>
            <div className="min-w-0 rounded-3xl bg-white/10 p-5 ring-1 sm:p-6 ring-white/20 backdrop-blur">
              <p className="font-bold">Not in Lagos or Abuja yet?</p>
              <p className="mb-4 mt-1 text-sm text-white/70">Join the waitlist for your city.</p>
              <div className="[&_input]:border-white/20">
                <WaitlistForm compact />
              </div>
            </div>
          </div>
        </div>
      </Reveal>
    </section>
  );
}

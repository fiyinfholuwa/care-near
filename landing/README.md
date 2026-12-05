# CareNear — Landing Page

Marketing site for CareNear (PRD §20), built with Next.js 16 (App Router), Tailwind CSS v4, Framer Motion and lucide-react.

## Run

```bash
npm install
cp .env.example .env.local   # optional
npm run dev                  # http://localhost:3000
npm run build && npm start   # production
npm run lint
```

## Environment variables

| Variable | Purpose | Default |
| --- | --- | --- |
| `NEXT_PUBLIC_API_BASE_URL` | Backend base URL. Empty means the waitlist uses a built-in mock. When set, the form POSTs to `${base}/api/v1/waitlist`. | empty (mock) |
| `NEXT_PUBLIC_APP_STORE_URL` | App Store link | `https://apps.apple.com/app/carenear` |
| `NEXT_PUBLIC_PLAY_STORE_URL` | Google Play link | `https://play.google.com/store/apps/details?id=com.carenear.app` |
| `NEXT_PUBLIC_DOWNLOAD_URL` | URL encoded in the download QR code | `https://carenear.ng/download` |
| `NEXT_PUBLIC_SITE_URL` | Canonical site URL for metadata | `https://carenear.ng` |

Waitlist request body: `{ "email": string, "role": "patient" | "doctor" | "facility", "city"?: string }`.
Expected response: `{ "message"?: string, "position"?: number }`.

## Structure

```
src/
  app/            layout.tsx (fonts, SEO metadata, providers), page.tsx, globals.css (theme tokens)
  config/site.ts  brand, SEO, store URLs (env-driven)
  data/           content.ts (all page copy), facilities.ts (demo listings), images.ts (photo URLs)
  lib/api.ts      submitWaitlist(): mock vs real backend
  components/
    ui/           DownloadProvider (modal + QR + toast context), WaitlistForm, StoreBadges,
                  Reveal, CountUp, SectionHeading, Toast, DownloadButton
    sections/     Navbar, Hero, PhoneMockup, TrustBar, HowItWorks, FindCare, TalkToDoctor,
                  Categories, ForDoctors, ForFacilities, Safety, Testimonials, Pricing, Faq,
                  FinalCta, Footer
```

Edit copy in `src/data/content.ts`; no component changes needed. Placeholder figures (trust stats, prices, testimonials, facility names) are for illustration and should be replaced with real data at launch.

## Interactive bits

- Animated hero phone (map with pulsing pins, rotating facility card, live video-call card)
- Count-up trust bar, auto-advancing clickable "How it works" stepper with live preview
- Radius chips (5/10/15/30 min) + Open now / Verified filters, with auto-expand when < 3 results (GEO-S1)
- Network simulator showing video → audio → chat fallback (PT-S2)
- Category grid with example nearby places, doctor earnings estimator (15% commission), facility claim-flow preview
- Monthly/yearly pricing toggle, testimonial carousel, FAQ accordion, mobile menu, active-section nav highlight
- "Get the app" modal: store badges, QR code, waitlist form with toast

Accessibility: skip link, landmarks, ARIA on tabs/radios/accordion/dialog (focus trap, Esc to close), visible focus rings, `prefers-reduced-motion` respected.

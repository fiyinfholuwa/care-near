export const siteConfig = {
  name: "CareNear",
  tagline: "Healthcare, five minutes away.",
  title: "CareNear | Talk to a Doctor and Find Pharmacies and Hospitals Near You",
  description:
    "Chat or video call verified doctors in minutes and find the nearest pharmacy, hospital or lab within a 5-minute walk.",
  keywords: [
    "online doctor",
    "telemedicine app",
    "pharmacy near me",
    "hospital near me",
    "24-hour pharmacy",
  ],
  siteUrl: process.env.NEXT_PUBLIC_SITE_URL || "https://carenear.ng",
  apiBaseUrl: process.env.NEXT_PUBLIC_API_BASE_URL || "",
  /** GA4 measurement ID. Analytics loads only after cookie consent. */
  gaMeasurementId: process.env.NEXT_PUBLIC_GA_MEASUREMENT_ID || "",
  appStoreUrl:
    process.env.NEXT_PUBLIC_APP_STORE_URL || "https://apps.apple.com/app/carenear",
  playStoreUrl:
    process.env.NEXT_PUBLIC_PLAY_STORE_URL ||
    "https://play.google.com/store/apps/details?id=com.carenear.app",
  downloadUrl: process.env.NEXT_PUBLIC_DOWNLOAD_URL || "https://carenear.ng/download",
  supportEmail: "hello@carenear.ng",
  whatsapp: "+234 800 000 0000",
  emergencyNumber: "112",
} as const;

import { portraits } from "./images";

export const navLinks = [
  { label: "How it works", href: "/#how-it-works" },
  { label: "Find care", href: "/#find-care" },
  { label: "Doctors", href: "/#doctors" },
  { label: "For Doctors", href: "/#for-doctors" },
  { label: "Pricing", href: "/#pricing" },
  { label: "FAQ", href: "/#faq" },
] as const;

export const hero = {
  headline: "Healthcare, five minutes away.",
  subheadline:
    "Talk to a verified doctor in minutes, and find the nearest pharmacy, hospital, lab or clinic, all in one app.",
  primaryCta: "Download the app",
  secondaryCta: "Talk to a doctor now",
  microcopy: "No queues. No guesswork. Available 24/7 on iOS and Android.",
};

export const trustStats = [
  { value: 500, suffix: "+", label: "verified doctors" },
  { value: 15000, suffix: "+", label: "mapped facilities" },
  { value: 5, prefix: "Under ", suffix: " min", label: "to connect" },
  { value: 256, suffix: "-bit", label: "encryption. Your data stays private" },
] as const;

export const steps = [
  {
    title: "Tell us what you need.",
    body: "Describe your symptoms or search for a pharmacy, hospital or lab.",
  },
  {
    title: "Connect instantly.",
    body: "Chat or video call a verified doctor, or see what is open near you, with walking time.",
  },
  {
    title: "Get sorted.",
    body: "Receive your prescription and find the nearest pharmacy to pick it up.",
  },
] as const;

export const findCare = {
  title: "Know what is close. Know it is open.",
  body: "CareNear shows pharmacies, hospitals, clinics, labs, dentists and more around you, with real walking time, opening hours and verified status. Need help in a hurry? One tap finds the nearest emergency facility.",
  bullets: [
    "See places within a 5-minute walk",
    "Open now, 24-hour and verified filters",
    "Directions in one tap",
    "Call or save places you trust",
    "Gyms and wellness centres too",
  ],
};

export const talkToDoctor = {
  title: "A doctor in your pocket.",
  body: "Chat, audio or video call licensed doctors from your phone or computer. Share photos, lab results and history safely. Get a digital prescription and follow-up care, without leaving home.",
  bullets: [
    "Connect in under 5 minutes",
    "Chat, audio and video in one place",
    "Works on weak networks",
    "Free follow-up chat for 72 hours",
    "Add your family to one account",
  ],
};

export const forDoctors = {
  title: "Practise on your terms.",
  body: "Set your hours, see patients from anywhere, write prescriptions in seconds, and get paid fast. Join a growing network of verified doctors.",
  cta: "Apply as a doctor",
  perks: [
    { label: "Weekly payouts", detail: "Funds in under 72 hours" },
    { label: "Your schedule", detail: "Go online when you're free" },
    { label: "Smart e-prescribing", detail: "Allergy & interaction checks" },
  ],
};

export const forFacilities = {
  title: "Be found by people who need you.",
  body: "Claim your free listing, update your hours and services, and get a verified badge so patients trust and visit you. Not on the map yet? Register your pharmacy, hospital, clinic or lab in the CareNear app.",
  cta: "Claim your listing",
  steps: [
    "Get the app and sign in as a Facility",
    "Claim your listing or register a new one",
    "Pin your entrance, add hours & services",
    "Upload licences (PCN, HEFAMAA, MLSCN)",
    "Verified within 72 hours",
  ],
};

export const safety = {
  title: "Your health, protected.",
  body: "Every doctor is licence-checked. Every facility is verified before it earns a badge. Your records are encrypted, never sold, and shared only with your consent.",
  pillars: [
    { title: "Licence-checked doctors", body: "Every licence is verified against the medical council register before a first consult." },
    { title: "Verified facilities", body: "Licence registers, owner claims, field checks and user reports, with the last verified date shown." },
    { title: "Encrypted records", body: "Encrypted in transit and at rest. Never sold. Shared only with your consent." },
    { title: "Emergency first", body: "Red-flag symptoms trigger emergency guidance and the nearest emergency facility instantly." },
  ],
};

export const testimonials = [
  { quote: "I found an open pharmacy at 11pm in two taps.", name: "Amaka", place: "Lagos", avatar: portraits.amaka, role: "Patient" },
  { quote: "My child had a fever and I spoke to a doctor in four minutes.", name: "Tunde", place: "Abuja", avatar: portraits.tunde, role: "Parent" },
  { quote: "I see patients between shifts and get paid weekly.", name: "Dr. Bello", place: "General Practitioner", avatar: portraits.bello, role: "Doctor" },
] as const;

export type BillingCycle = "monthly" | "yearly";

export const pricingPlans = [
  {
    id: "payg",
    name: "Pay as you go",
    description: "Perfect when you just need a doctor now.",
    price: { monthly: 5000, yearly: 5000 },
    unit: "per consultation",
    features: ["Chat, audio or video consult", "e-Prescription with QR", "72-hour free follow-up chat", "Nearby pharmacy handoff"],
    highlighted: false,
    cta: "Start a consult",
  },
  {
    id: "individual",
    name: "Individual plan",
    description: "For people who want care on tap.",
    price: { monthly: 9500, yearly: 7900 },
    unit: "/month",
    features: ["Includes 3 consults / month", "Priority queue", "Health records & reminders", "Everything in Pay as you go"],
    highlighted: true,
    cta: "Choose Individual",
  },
  {
    id: "family",
    name: "Family plan",
    description: "One account for the whole household.",
    price: { monthly: 19500, yearly: 16500 },
    unit: "/month",
    features: ["Up to 6 people", "Includes 8 consults / month", "Shared family records", "Everything in Individual"],
    highlighted: false,
    cta: "Choose Family",
  },
] as const;

export const pricingNote = "Finding nearby care is always free.";

export const faqs = [
  { q: "Is CareNear a replacement for emergency care?", a: "No. In an emergency, use the Emergency button or call your local emergency number." },
  { q: "Are the doctors real and licensed?", a: "Yes. We verify licence numbers and credentials before any doctor takes a consultation." },
  { q: "Can I get a prescription?", a: "Yes, where a doctor judges it appropriate. You can then see the nearest pharmacies." },
  { q: "What if my network is poor?", a: "The call automatically switches from video to audio or chat." },
  { q: "Is my information private?", a: "Yes. Your data is encrypted and only shared with your consent." },
  { q: "How are places verified?", a: "Through licence registers, owner claims, field checks and user reports, with the last verified date shown." },
  { q: "How do I list my pharmacy or clinic?", a: "Tap \"Claim your listing\" and follow the steps." },
] as const;

export const finalCta = {
  headline: "Your next step in healthcare starts here.",
  body: "Join thousands finding care faster. Download CareNear today.",
};

export const footerLinks = [
  { label: "About", href: "/about" },
  { label: "Careers", href: "/careers" },
  { label: "Blog", href: "/blog" },
  { label: "For Doctors", href: "/#for-doctors" },
  { label: "For Facilities", href: "/#for-facilities" },
  { label: "Privacy Policy", href: "/privacy" },
  { label: "Terms", href: "/terms" },
  { label: "Telemedicine Consent", href: "/telemedicine-consent" },
  { label: "Cookie Policy", href: "/cookies" },
  { label: "Contact", href: "/contact" },
] as const;

export const disclaimer = "CareNear does not replace emergency services.";

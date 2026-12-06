import { images } from "./images";

export interface BlogPost {
  slug: string;
  title: string;
  excerpt: string;
  tag: string;
  date: string;
  readMinutes: number;
  image: string;
  imageAlt: string;
  body: { heading?: string; text: string }[];
}

export const posts: BlogPost[] = [
  {
    slug: "when-to-see-a-doctor-online",
    title: "When to see a doctor online – and when to go in person",
    excerpt: "Remote consultations are great for many everyday problems. Here is how to tell when you need in-person or emergency care instead.",
    tag: "Using CareNear",
    date: "2 December 2026",
    readMinutes: 4,
    image: images.doctorPhone,
    imageAlt: "Doctor holding a phone during a video consultation",
    body: [
      {
        text: "Many common problems can be assessed safely by chat, audio or video: fevers, coughs and colds, rashes you can photograph, stomach upsets, repeat prescriptions, and questions about test results or medicines.",
      },
      {
        heading: "Go to emergency care straight away if you have",
        text: "Chest pain, difficulty breathing, heavy bleeding, sudden weakness of the face or an arm, slurred speech, a seizure, or thoughts of harming yourself. Call 112 or use the Emergency button in the app to find the nearest emergency facility. CareNear will show you emergency guidance instead of a consultation if you report these symptoms.",
      },
      {
        heading: "Book an in-person visit when",
        text: "A doctor needs to examine you physically, you need a procedure, or your symptoms have not improved after a remote consultation. Your CareNear doctor will tell you if this is the case and can point you to the nearest suitable clinic or lab.",
      },
    ],
  },
  {
    slug: "malaria-season-checklist",
    title: "Malaria season: a five-point checklist for your family",
    excerpt: "Rainy season brings more mosquitoes. Simple steps that cut your family's risk, and what to do if fever starts.",
    tag: "Prevention",
    date: "24 November 2026",
    readMinutes: 3,
    image: images.pills,
    imageAlt: "Medicine packs on a pharmacy shelf",
    body: [
      { heading: "1. Sleep under a treated net", text: "Most bites happen between dusk and dawn. Check nets for holes and tuck them under the mattress." },
      { heading: "2. Clear standing water", text: "Empty buckets, tyres and blocked gutters around your home every week." },
      { heading: "3. Test before you treat", text: "Fever is not always malaria. A rapid test at a pharmacy or lab takes about 15 minutes – CareNear shows which ones nearby are open." },
      { heading: "4. Finish the full course", text: "If you are prescribed an antimalarial, take every dose even when you feel better." },
      { heading: "5. Know the danger signs", text: "In children, seek urgent care for drowsiness, convulsions, repeated vomiting or difficulty breathing." },
    ],
  },
  {
    slug: "how-we-verify-pharmacies",
    title: "How we verify pharmacies, clinics and labs",
    excerpt: "The Verified badge can't be bought. Here is exactly what a facility goes through before it gets one.",
    tag: "Trust & safety",
    date: "15 November 2026",
    readMinutes: 3,
    image: images.pharmacist,
    imageAlt: "Pharmacist serving a customer at the counter",
    body: [
      {
        text: "Every listing on CareNear starts as unverified. To earn the badge, a facility's representative registers or claims the listing in the CareNear app, pins the exact entrance on the map, and uploads the licences that apply to them: a PCN premises licence for pharmacies, a state health licence and the medical director's MDCN licence for hospitals and clinics, or MLSCN accreditation for labs.",
      },
      {
        heading: "Checked by people, not payments",
        text: "Our verification officers check each document against the regulator's register, usually within 72 hours. Paying for a facility plan never grants the badge or changes how we rank places for your care.",
      },
      {
        heading: "Kept fresh",
        text: "Every listing shows when it was last verified. If you spot wrong hours or a closed shop, tap “Report wrong info” – reports go straight to our data team.",
      },
    ],
  },
];

export function getPost(slug: string) {
  return posts.find((p) => p.slug === slug);
}

export type CategoryId =
  | "pharmacy" | "hospital" | "clinic" | "lab" | "dentist"
  | "eye" | "maternity" | "mental" | "emergency" | "wellness";

export interface Category {
  id: CategoryId;
  label: string;
  emoji: string;
  examples: { name: string; walk: number; open: string }[];
}

export const categories: Category[] = [
  { id: "pharmacy", label: "Pharmacies", emoji: "💊", examples: [
    { name: "Greenlife Pharmacy", walk: 4, open: "Open until 11pm" },
    { name: "Lekki Care Pharmacy", walk: 7, open: "Open 24 hours" } ] },
  { id: "hospital", label: "Hospitals", emoji: "🏥", examples: [
    { name: "Harbourview Hospital", walk: 9, open: "Open 24 hours" },
    { name: "Marina General Hospital", walk: 14, open: "Open 24 hours" } ] },
  { id: "clinic", label: "Clinics", emoji: "🩺", examples: [
    { name: "Palmgrove Family Clinic", walk: 5, open: "Open until 8pm" },
    { name: "CityCare Clinic", walk: 11, open: "Open until 6pm" } ] },
  { id: "lab", label: "Labs", emoji: "🧪", examples: [
    { name: "ClearPath Diagnostics", walk: 6, open: "Open until 7pm" },
    { name: "Unity Medical Lab", walk: 12, open: "Open until 5pm" } ] },
  { id: "dentist", label: "Dentists", emoji: "🦷", examples: [
    { name: "SmileWell Dental", walk: 8, open: "Open until 6pm" },
    { name: "Pearl Dental Studio", walk: 13, open: "Opens 9am" } ] },
  { id: "eye", label: "Eye care", emoji: "👁️", examples: [
    { name: "BrightSight Eye Clinic", walk: 10, open: "Open until 5pm" },
    { name: "ClearView Optics", walk: 6, open: "Open until 7pm" } ] },
  { id: "maternity", label: "Maternity", emoji: "🤱", examples: [
    { name: "Mother & Child Centre", walk: 12, open: "Open 24 hours" },
    { name: "Bloom Maternity", walk: 15, open: "Open 24 hours" } ] },
  { id: "mental", label: "Mental health", emoji: "🧠", examples: [
    { name: "Mindful Space Lagos", walk: 9, open: "Open until 7pm" },
    { name: "Serenity Counselling", walk: 14, open: "By appointment" } ] },
  { id: "emergency", label: "Emergency", emoji: "🚑", examples: [
    { name: "Ikeja Emergency Centre", walk: 11, open: "Open 24 hours" },
    { name: "Island 24h A&E", walk: 8, open: "Open 24 hours" } ] },
  { id: "wellness", label: "Gyms and wellness", emoji: "🏋️", examples: [
    { name: "Fitness Lounge VI", walk: 5, open: "Open until 10pm" },
    { name: "Zen Spa & Wellness", walk: 10, open: "Open until 9pm" } ] },
];

export type RadiusMinutes = 5 | 10 | 15 | 30;
export const radiusOptions: RadiusMinutes[] = [5, 10, 15, 30];

export interface NearbyPlace {
  name: string;
  type: string;
  walk: number;
  status: "open" | "closing" | "closed";
  hours: string;
  verified: boolean;
  rating: number;
}

export const nearbyPlaces: NearbyPlace[] = [
  { name: "Greenlife Pharmacy", type: "Pharmacy", walk: 4, status: "open", hours: "Open until 11pm", verified: true, rating: 4.8 },
  { name: "Palmgrove Family Clinic", type: "Clinic", walk: 5, status: "open", hours: "Open until 8pm", verified: true, rating: 4.6 },
  { name: "Fitness Lounge VI", type: "Gym", walk: 5, status: "open", hours: "Open until 10pm", verified: false, rating: 4.3 },
  { name: "ClearPath Diagnostics", type: "Lab", walk: 6, status: "closing", hours: "Closes in 40 min", verified: true, rating: 4.5 },
  { name: "Lekki Care Pharmacy", type: "Pharmacy", walk: 7, status: "open", hours: "Open 24 hours", verified: true, rating: 4.7 },
  { name: "SmileWell Dental", type: "Dentist", walk: 8, status: "open", hours: "Open until 6pm", verified: true, rating: 4.4 },
  { name: "Harbourview Hospital", type: "Hospital", walk: 9, status: "open", hours: "Open 24 hours", verified: true, rating: 4.7 },
  { name: "CityCare Clinic", type: "Clinic", walk: 11, status: "closed", hours: "Opens 8am", verified: false, rating: 4.1 },
  { name: "Marina General Hospital", type: "Hospital", walk: 14, status: "open", hours: "Open 24 hours", verified: true, rating: 4.6 },
  { name: "Mother & Child Centre", type: "Maternity", walk: 18, status: "open", hours: "Open 24 hours", verified: true, rating: 4.8 },
  { name: "BrightSight Eye Clinic", type: "Eye care", walk: 22, status: "open", hours: "Open until 5pm", verified: true, rating: 4.5 },
  { name: "Ikeja Emergency Centre", type: "Emergency", walk: 27, status: "open", hours: "Open 24 hours", verified: true, rating: 4.2 },
];

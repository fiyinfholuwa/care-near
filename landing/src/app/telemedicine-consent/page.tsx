import type { Metadata } from "next";
import { LegalDocument } from "@/components/pages/LegalDocument";
import { telemedicineConsent } from "@/data/legal";

export const metadata: Metadata = {
  title: "Telemedicine Consent | CareNear",
  description: "How remote consultations on CareNear work, their limits, and your choices.",
};

export default function TelemedicineConsentPage() {
  return <LegalDocument doc={telemedicineConsent} />;
}

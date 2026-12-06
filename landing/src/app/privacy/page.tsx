import type { Metadata } from "next";
import { LegalDocument } from "@/components/pages/LegalDocument";
import { privacyPolicy } from "@/data/legal";

export const metadata: Metadata = {
  title: "Privacy Policy | CareNear",
  description: "How CareNear collects, protects and uses your personal and health information under the Nigeria Data Protection Act 2023.",
};

export default function PrivacyPage() {
  return <LegalDocument doc={privacyPolicy} />;
}

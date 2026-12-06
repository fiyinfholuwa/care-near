import type { Metadata } from "next";
import { LegalDocument } from "@/components/pages/LegalDocument";
import { termsOfService } from "@/data/legal";

export const metadata: Metadata = {
  title: "Terms of Service | CareNear",
  description: "The terms that govern your use of the CareNear website and apps.",
};

export default function TermsPage() {
  return <LegalDocument doc={termsOfService} />;
}

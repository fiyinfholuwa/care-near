import type { Metadata } from "next";
import { CookieSettingsButton } from "@/components/consent/CookieConsent";
import { LegalDocument } from "@/components/pages/LegalDocument";
import { cookiePolicy } from "@/data/legal";
import { COOKIE_TABLE } from "@/lib/consent";

export const metadata: Metadata = {
  title: "Cookie Policy | CareNear",
  description: "Which cookies CareNear uses, why, and how to change your choice.",
};

export default function CookiesPage() {
  return (
    <LegalDocument
      doc={cookiePolicy}
      after={
        <div className="space-y-6">
          <div className="overflow-x-auto rounded-2xl border border-slate-200">
            <table className="w-full min-w-[560px] text-left text-sm">
              <caption className="sr-only">Cookies used on carenear.ng</caption>
              <thead className="bg-slate-50 text-xs uppercase tracking-wider text-slate-500">
                <tr>
                  <th scope="col" className="px-4 py-3">Cookie</th>
                  <th scope="col" className="px-4 py-3">Category</th>
                  <th scope="col" className="px-4 py-3">Purpose</th>
                  <th scope="col" className="px-4 py-3">Duration</th>
                  <th scope="col" className="px-4 py-3">Set by</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {COOKIE_TABLE.map((c) => (
                  <tr key={c.name}>
                    <td className="px-4 py-3 font-mono text-xs text-ink">{c.name}</td>
                    <td className="px-4 py-3">{c.category}</td>
                    <td className="px-4 py-3 text-slate-600">{c.purpose}</td>
                    <td className="px-4 py-3">{c.duration}</td>
                    <td className="px-4 py-3">{c.provider}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          <CookieSettingsButton className="min-h-11 rounded-full bg-primary px-6 font-semibold text-white transition hover:bg-primary-dark" />
        </div>
      }
    />
  );
}

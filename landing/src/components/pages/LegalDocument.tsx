import type { LegalDoc } from "@/data/legal";
import { PageShell } from "./PageShell";

function slug(s: string) {
  return s.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/(^-|-$)/g, "");
}

/** Renders a legal document with a table of contents. */
export function LegalDocument({ doc, after }: { doc: LegalDoc; after?: React.ReactNode }) {
  return (
    <PageShell eyebrow="Legal" title={doc.title} intro={<p>{doc.intro}</p>}>
      <p className="text-sm text-slate-500">Last updated {doc.updated}</p>
      <div className="mt-8 grid grid-cols-1 gap-10 lg:grid-cols-[220px_1fr]">
        <nav aria-label="On this page" className="min-w-0 lg:sticky lg:top-28 lg:self-start">
          <p className="text-xs font-bold uppercase tracking-wider text-slate-500">On this page</p>
          <ol className="mt-3 space-y-1 text-sm">
            {doc.sections.map((s, i) => (
              <li key={s.heading}>
                <a href={`#${slug(s.heading)}`} className="flex min-h-9 items-center text-slate-600 hover:text-primary">
                  {i + 1}. {s.heading}
                </a>
              </li>
            ))}
          </ol>
        </nav>
        <article className="min-w-0 space-y-10">
          {doc.sections.map((s, i) => (
            <section key={s.heading} id={slug(s.heading)} aria-labelledby={`${slug(s.heading)}-h`}>
              <h2 id={`${slug(s.heading)}-h`} className="text-xl font-bold text-ink">
                {i + 1}. {s.heading}
              </h2>
              {s.paragraphs?.map((p) => (
                <p key={p} className="mt-3 leading-relaxed text-slate-700">
                  {p}
                </p>
              ))}
              {s.bullets && (
                <ul className="mt-3 list-disc space-y-2 pl-5 text-slate-700 marker:text-primary">
                  {s.bullets.map((b) => (
                    <li key={b} className="leading-relaxed">
                      {b}
                    </li>
                  ))}
                </ul>
              )}
            </section>
          ))}
          {after}
        </article>
      </div>
    </PageShell>
  );
}

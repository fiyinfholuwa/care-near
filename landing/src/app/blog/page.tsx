import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { PageShell } from "@/components/pages/PageShell";
import { posts } from "@/data/blog";

export const metadata: Metadata = {
  title: "Blog | CareNear",
  description: "Practical health guides and news from CareNear: when to see a doctor online, prevention tips and how we verify facilities.",
};

export default function BlogPage() {
  return (
    <PageShell eyebrow="Blog" title="Health, made practical." intro={<p>Short, clear guides from the CareNear team and our clinical advisers.</p>}>
      <ul className="mt-2 grid grid-cols-1 gap-6 md:grid-cols-2">
        {posts.map((p, i) => (
          <li key={p.slug} className={i === 0 ? "md:col-span-2" : ""}>
            <Link
              href={`/blog/${p.slug}`}
              className="group block overflow-hidden rounded-3xl border border-slate-200 bg-white transition hover:-translate-y-1 hover:shadow-xl"
            >
              <div className={`relative ${i === 0 ? "aspect-[16/7]" : "aspect-[16/9]"}`}>
                <Image src={p.image} alt={p.imageAlt} fill sizes="(min-width: 768px) 50vw, 100vw" className="object-cover transition duration-500 group-hover:scale-105" />
              </div>
              <div className="p-6">
                <p className="text-xs font-semibold uppercase tracking-wider text-primary">
                  {p.tag} · {p.readMinutes} min read
                </p>
                <h2 className="mt-2 text-xl font-bold text-ink group-hover:text-primary">{p.title}</h2>
                <p className="mt-2 text-sm leading-relaxed text-slate-600">{p.excerpt}</p>
                <p className="mt-4 text-xs text-slate-500">{p.date}</p>
              </div>
            </Link>
          </li>
        ))}
      </ul>
    </PageShell>
  );
}

import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ArrowLeft } from "lucide-react";
import { PageShell } from "@/components/pages/PageShell";
import { getPost, posts } from "@/data/blog";

export function generateStaticParams() {
  return posts.map((p) => ({ slug: p.slug }));
}

export async function generateMetadata({ params }: { params: Promise<{ slug: string }> }): Promise<Metadata> {
  const post = getPost((await params).slug);
  return post ? { title: `${post.title} | CareNear`, description: post.excerpt } : {};
}

export default async function BlogPostPage({ params }: { params: Promise<{ slug: string }> }) {
  const post = getPost((await params).slug);
  if (!post) notFound();

  return (
    <PageShell eyebrow={`${post.tag} · ${post.readMinutes} min read`} title={post.title} intro={<p>{post.excerpt}</p>}>
      <p className="text-sm text-slate-500">{post.date} · CareNear team</p>
      <div className="relative mt-6 aspect-[16/8] overflow-hidden rounded-3xl">
        <Image src={post.image} alt={post.imageAlt} fill priority sizes="(min-width: 1024px) 896px, 100vw" className="object-cover" />
      </div>
      <article className="mx-auto mt-10 max-w-2xl space-y-6">
        {post.body.map((b, i) => (
          <section key={i}>
            {b.heading && <h2 className="text-xl font-bold text-ink">{b.heading}</h2>}
            <p className="mt-2 text-lg leading-relaxed text-slate-700">{b.text}</p>
          </section>
        ))}
        <p className="rounded-2xl bg-mint/50 p-4 text-sm text-slate-700">
          This article is general information, not medical advice. For advice about your own health, talk to a doctor.
        </p>
        <Link href="/blog" className="inline-flex min-h-11 items-center gap-2 font-semibold text-primary hover:underline">
          <ArrowLeft className="h-4 w-4" aria-hidden="true" /> All articles
        </Link>
      </article>
    </PageShell>
  );
}

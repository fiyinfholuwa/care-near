import { Reveal } from "./Reveal";

interface SectionHeadingProps {
  eyebrow?: string;
  title: string;
  body?: string;
  align?: "left" | "center";
  id?: string;
  invert?: boolean;
}

export function SectionHeading({ eyebrow, title, body, align = "center", id, invert }: SectionHeadingProps) {
  const center = align === "center";
  return (
    <Reveal className={center ? "mx-auto max-w-2xl text-center" : "max-w-xl"}>
      {eyebrow && (
        <p className={`mb-3 text-sm font-semibold uppercase tracking-[0.18em] ${invert ? "text-mint" : "text-primary"}`}>
          {eyebrow}
        </p>
      )}
      <h2 id={id} className={`text-3xl font-extrabold tracking-tight sm:text-4xl ${invert ? "text-white" : "text-ink"}`}>
        {title}
      </h2>
      {body && <p className={`mt-4 text-lg leading-relaxed ${invert ? "text-white/80" : "text-slate-600"}`}>{body}</p>}
    </Reveal>
  );
}

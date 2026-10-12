import {GlassCard} from "@/components/GlassCard";

export function FeatureCaption({
  eyebrow,
  title,
  anchor,
  notes
}: {
  eyebrow: string;
  title: string;
  anchor: string;
  notes: string[];
}) {
  return (
    <div className="max-w-[590px]">
      <div className="text-sm font-semibold uppercase tracking-[0.28em] text-sage-700">{eyebrow}</div>
      <h1 className="mt-5 text-[64px] font-semibold leading-[1.02] text-ink">{title}</h1>
      <p className="mt-7 max-w-[520px] text-2xl leading-10 text-[#526052]">{anchor}</p>
      <div className="mt-9 grid grid-cols-2 gap-4">
        {notes.map((note) => (
          <GlassCard key={note} className="rounded-3xl p-4">
            <p className="text-sm leading-6 text-muted">{note}</p>
          </GlassCard>
        ))}
      </div>
    </div>
  );
}

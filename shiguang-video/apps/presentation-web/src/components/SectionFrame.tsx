import {StageSection} from "@/content/sections";

export function SectionFrame({
  section,
  children
}: {
  section: StageSection;
  children: React.ReactNode;
}) {
  return (
    <section aria-label={section.title} className="relative h-full w-full">
      {children}
    </section>
  );
}

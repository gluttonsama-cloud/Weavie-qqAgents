import {cn} from "@/components/utils";

export function GlassCard({
  children,
  className
}: {
  children: React.ReactNode;
  className?: string;
}) {
  return <div className={cn("glass rounded-[28px] p-6", className)}>{children}</div>;
}

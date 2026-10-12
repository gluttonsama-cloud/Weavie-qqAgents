export function LabelLine({label, className}: {label: string; className?: string}) {
  return (
    <div className={`flex items-center gap-3 text-sm font-medium text-sage-700 ${className ?? ""}`}>
      <span className="h-px w-16 bg-sage-300" />
      <span>{label}</span>
    </div>
  );
}

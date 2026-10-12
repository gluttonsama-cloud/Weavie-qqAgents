export function CameraStage({children}: {children: React.ReactNode}) {
  return (
    <div className="relative overflow-hidden rounded-[36px] border border-white/70 bg-white/35 shadow-glass backdrop-blur-2xl">
      <div className="absolute inset-0 bg-[radial-gradient(circle_at_70%_20%,rgba(169,201,170,0.22),transparent_30%)]" />
      <div className="relative">{children}</div>
    </div>
  );
}

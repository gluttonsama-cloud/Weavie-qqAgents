"use client";

import { motion } from "framer-motion";
import { MediaAsset } from "@/content/assets";

const sizeClass = {
  sm: "w-[220px]",
  md: "w-[280px]",
  lg: "w-[340px]",
  xl: "w-[400px]"
};

export function PhoneMockup({
  src,
  asset,
  label = "Flutter App",
  size = "lg",
  className = "",
  delay = 0
}: {
  src?: string;
  asset?: MediaAsset;
  label?: string;
  size?: keyof typeof sizeClass;
  className?: string;
  delay?: number;
}) {
  const isVideo = src?.endsWith(".mp4");
  const shouldPlaceholder = asset?.status === "needed" || !src;

  return (
    <motion.div
      className={`relative aspect-[9/19.5] ${sizeClass[size]} rounded-[48px] bg-[#111] p-[10px] shadow-[0_50px_100px_-20px_rgba(0,0,0,0.3)] ${className}`}
      initial={{ opacity: 0, y: 50, scale: 0.9 }}
      animate={{ opacity: 1, y: 0, scale: 1 }}
      transition={{ 
        duration: 1.2, 
        delay, 
        ease: [0.16, 1, 0.3, 1],
        scale: { duration: 1.5, ease: [0.16, 1, 0.3, 1] }
      }}
    >
      {/* Speaker/Sensors */}
      <div className="absolute left-1/2 top-[24px] z-20 h-[5px] w-[60px] -translate-x-1/2 rounded-full bg-[#222]" />
      
      {/* Screen Container */}
      <div className="relative h-full w-full overflow-hidden rounded-[38px] bg-[#f8f5ed] shadow-inner">
        {shouldPlaceholder ? (
          <Placeholder label={label} asset={asset} />
        ) : isVideo ? (
          <video 
            key={src}
            className="h-full w-full object-cover" 
            src={encodeURI(src)} 
            autoPlay 
            loop 
            playsInline 
            muted 
            preload="auto"
          />
        ) : (
          <img className="h-full w-full object-cover" src={src} alt={label} />
        )}
        
        {/* Reflection Overlays */}
        <div className="pointer-events-none absolute inset-0 bg-gradient-to-tr from-white/10 via-transparent to-white/5" />
      </div>

      {/* Device Bezel Reflection */}
      <div className="pointer-events-none absolute inset-0 rounded-[48px] border-[1px] border-white/15" />
      
      {/* Side Buttons */}
      <div className="absolute -left-[2px] top-24 h-12 w-[3px] rounded-r-sm bg-[#222]" />
      <div className="absolute -right-[2px] top-32 h-20 w-[3px] rounded-l-sm bg-[#222]" />
    </motion.div>
  );
}

function Placeholder({ label, asset }: { label: string; asset?: MediaAsset }) {
  return (
    <div className="flex h-full flex-col justify-between bg-gradient-to-b from-[#fbf8ef] to-[#f0f4ef] p-8 text-[#263028]">
      <div>
        <div className="mb-6 h-1 w-12 rounded-full bg-[#3f6546]/20" />
        <div className="text-[10px] font-bold uppercase tracking-[0.2em] text-[#3f6546]/60">
          Source: {asset?.id ?? "PROTOTYPE"}
        </div>
        <h3 className="mt-4 font-serif text-[28px] italic leading-[1.1] text-[#1c221e]">
          {asset?.title ?? label}
        </h3>
        <p className="mt-6 text-[14px] leading-[1.6] text-[#687168]/80">
          {asset?.spec ?? "Wait for high-fidelity screen recording."}
        </p>
      </div>
      
      <div className="rounded-3xl border border-[#d8decf]/50 bg-white/50 backdrop-blur-sm p-5 shadow-sm">
        <div className="text-[10px] font-bold uppercase tracking-[0.1em] text-[#74816f]">Asset Path</div>
        <div className="mt-2 break-all font-mono text-[11px] text-[#3f6546]">
          {asset?.path.split("/").pop() ?? "capture_01.png"}
        </div>
      </div>
    </div>
  );
}

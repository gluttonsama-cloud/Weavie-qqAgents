"use client";

import { motion } from "framer-motion";
import { ReactNode } from "react";

export function HeroTitle({ children, className = "" }: { children: ReactNode; className?: string }) {
  return (
    <motion.h1
      className={`text-[92px] font-medium leading-[0.88] tracking-[-0.04em] ${className}`}
      initial={{ opacity: 0, y: 30, rotateX: 20 }}
      animate={{ opacity: 1, y: 0, rotateX: 0 }}
      transition={{ duration: 0.8, ease: [0.16, 1, 0.3, 1] }}
    >
      {children}
    </motion.h1>
  );
}

export function MagazineLabel({ children, className = "" }: { children: ReactNode; className?: string }) {
  return (
    <div className={`flex items-center gap-4 text-xs font-bold tracking-[0.2em] uppercase text-[#3f6546] ${className}`}>
      <span className="h-[1px] w-8 bg-[#3f6546]/30" />
      {children}
    </div>
  );
}

export function FeatureTag({ children, className = "" }: { children: ReactNode; className?: string }) {
  return (
    <motion.div
      className={`px-4 py-1.5 rounded-full border border-[#d8decf] bg-white/40 backdrop-blur-md text-[13px] font-semibold text-[#3f6546] ${className}`}
      whileHover={{ scale: 1.05, backgroundColor: "rgba(255,255,255,0.8)" }}
    >
      {children}
    </motion.div>
  );
}

export function SpatialCard({ children, className = "", delay = 0 }: { children: ReactNode; className?: string; delay?: number }) {
  return (
    <motion.div
      className={`premium-glass rounded-[32px] p-8 ${className}`}
      initial={{ opacity: 0, z: -100, y: 40 }}
      animate={{ opacity: 1, z: 0, y: 0 }}
      transition={{ duration: 0.8, delay, ease: [0.16, 1, 0.3, 1] }}
    >
      {children}
    </motion.div>
  );
}

export function IndicativeLine({ className = "" }: { className?: string }) {
  return (
    <div className={`h-[1px] bg-gradient-to-r from-[#3f6546]/40 to-transparent ${className}`} />
  );
}

export function NumberBadge({ number }: { number: string | number }) {
  return (
    <div className="flex items-center gap-3">
      <span className="text-[42px] font-medium font-serif italic text-[#3f6546]/20 leading-none">
        {String(number).padStart(2, '0')}
      </span>
      <div className="h-[1px] w-6 bg-[#3f6546]/20" />
    </div>
  );
}

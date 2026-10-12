"use client";

import { motion } from "framer-motion";
import { sections } from "@/content/sections";

export function ProgressIndicator({
  index,
  onSelect
}: {
  index: number;
  onSelect: (next: number) => void;
}) {
  return (
    <div className="flex items-center gap-4 bg-white/40 backdrop-blur-xl px-6 py-4 rounded-full border border-white/40 shadow-[0_20px_50px_rgba(0,0,0,0.1)]">
      {sections.map((section, i) => (
        <button
          key={section.id}
          aria-label={`切换到 ${section.title}`}
          className="group relative"
          type="button"
          onClick={() => onSelect(i)}
        >
          <div className="relative flex h-3 items-center justify-center">
            <motion.div
              className="rounded-full transition-all duration-500"
              animate={{
                width: i === index ? 24 : 6,
                height: i === index ? 6 : 6,
                backgroundColor: i === index ? "#3f6546" : i < index ? "#3f6546" : "#d8decf",
                opacity: i === index ? 1 : i < index ? 0.4 : 0.6
              }}
            />
          </div>
          
          {/* Tooltip */}
          <div className="absolute -top-12 left-1/2 -translate-x-1/2 whitespace-nowrap pointer-events-none">
            <motion.div 
              className="px-3 py-1.5 rounded-lg bg-[#1c221e] text-white text-[11px] font-bold tracking-wider uppercase opacity-0 group-hover:opacity-100 transition-opacity"
              initial={{ y: 5 }}
              whileHover={{ y: 0 }}
            >
              {section.title}
            </motion.div>
          </div>
        </button>
      ))}
    </div>
  );
}

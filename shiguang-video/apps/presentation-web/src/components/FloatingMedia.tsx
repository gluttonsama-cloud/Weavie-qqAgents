import {motion} from "framer-motion";

export function FloatingMedia({
  src,
  className,
  delay = 0,
  alt = ""
}: {
  src: string;
  className?: string;
  delay?: number;
  alt?: string;
}) {
  return (
    <motion.img
      alt={alt}
      animate={{y: [0, -10, 0]}}
      className={className}
      initial={{opacity: 0, y: 20, scale: 0.96}}
      src={src}
      transition={{
        opacity: {duration: 0.7, delay},
        y: {duration: 5.5, repeat: Infinity, ease: "easeInOut", delay},
        scale: {duration: 0.7, delay}
      }}
    />
  );
}

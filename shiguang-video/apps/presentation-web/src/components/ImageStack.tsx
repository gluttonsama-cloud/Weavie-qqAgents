import {motion} from "framer-motion";

export function ImageStack({
  images
}: {
  images: Array<{src: string; alt: string; label: string}>;
}) {
  return (
    <div className="relative h-[560px] w-full">
      {images.map((image, index) => (
        <motion.div
          key={image.src}
          animate={{opacity: 1, y: 0, rotate: [-1.2, 0.6, -0.4][index % 3]}}
          className="absolute rounded-[30px] border border-white/70 bg-white/55 p-3 shadow-glass backdrop-blur-2xl"
          initial={{opacity: 0, y: 34, rotate: 0}}
          style={{
            left: `${index * 15}%`,
            top: `${index * 12}%`,
            width: "46%",
            zIndex: 10 + index
          }}
          transition={{duration: 0.55, delay: index * 0.12}}
        >
          <img alt={image.alt} className="aspect-[9/16] w-full rounded-[22px] object-cover" src={image.src} />
          <div className="px-2 py-3 text-sm font-semibold text-sage-700">{image.label}</div>
        </motion.div>
      ))}
    </div>
  );
}

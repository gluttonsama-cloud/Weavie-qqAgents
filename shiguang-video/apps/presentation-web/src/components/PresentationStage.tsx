"use client";

import { useEffect, useMemo, useState, useRef } from "react";
import type { ComponentType } from "react";
import { motion, AnimatePresence } from "framer-motion";
import {
  Bot,
  Camera,
  CheckCircle2,
  ChevronRight,
  Database,
  Droplets,
  HeartPulse,
  Home,
  MessageCircle,
  ScanLine,
  ShieldCheck,
  Sparkles,
  Store,
  Utensils,
  User,
  Trophy,
  Target,
  Activity
} from "lucide-react";
import { PhoneMockup } from "@/components/PhoneMockup";
import { ProgressIndicator } from "@/components/ProgressIndicator";
import { MediaAsset, getAsset } from "@/content/assets";
import { StageSection, sections } from "@/content/sections";
import { 
  HeroTitle, 
  MagazineLabel, 
  FeatureTag, 
  SpatialCard, 
  NumberBadge,
  IndicativeLine
} from "@/components/MagazineElement";

const sceneIcons: Record<StageSection["scene"], ComponentType<{ size?: number; className?: string }>> = {
  opening: Sparkles,
  chat: MessageCircle,
  person: User,
  dynamic: ScanLine,
  starmap: Activity,
  suggestions: Bot,
  supplementary: ShieldCheck,
  closing: HeartPulse
};

// Premium Scene Accents - Magazine Color Palettes
const sceneStyles: Record<StageSection["scene"], { bg: string; accent: string; contrast: string; text: string; isDark: boolean }> = {
  opening: { bg: "bg-[#f8f9fa]", accent: "text-[#2d3436]", contrast: "bg-[#e9ecef]", text: "text-[#1c221e]", isDark: false },
  chat: { bg: "bg-[#f0f7ff]", accent: "text-[#0052cc]", contrast: "bg-[#ffffff]", text: "text-[#1c221e]", isDark: false },
  person: { bg: "bg-[#f5fcf9]", accent: "text-[#006b5f]", contrast: "bg-[#ffffff]", text: "text-[#1c221e]", isDark: false },
  dynamic: { bg: "bg-[#fffcf0]", accent: "text-[#855e00]", contrast: "bg-[#ffffff]", text: "text-[#1c221e]", isDark: false },
  starmap: { bg: "bg-[#0a0e14]", accent: "text-[#4fd1c5]", contrast: "bg-[#1a202c]", text: "text-white", isDark: true },
  suggestions: { bg: "bg-[#f6f5ff]", accent: "text-[#4c3ce2]", contrast: "bg-[#ffffff]", text: "text-[#1c221e]", isDark: false },
  supplementary: { bg: "bg-[#fdf8f5]", accent: "text-[#845ef7]", contrast: "bg-[#ffffff]", text: "text-[#1c221e]", isDark: false },
  closing: { bg: "bg-gradient-to-b from-[#fffcf9] via-[#fff5f0] to-[#fffcf9]", accent: "text-[#d35400]", contrast: "bg-white/60", text: "text-[#4a3f35]", isDark: false }
};

export function PresentationStage() {
  const [index, setIndex] = useState(0);
  const section = sections[index];

  const go = (next: number) => {
    const nextIndex = Math.max(0, Math.min(sections.length - 1, next));
    setIndex(nextIndex);
    window.history.replaceState(null, "", `#${sections[nextIndex].id}`);
  };

  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key === "ArrowRight" || event.key === "PageDown" || event.key === " ") go(index + 1);
      if (event.key === "ArrowLeft" || event.key === "PageUp") go(index - 1);
    };
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [index]);

  useEffect(() => {
    const onHashChange = () => {
      const hash = window.location.hash.replace("#", "");
      const hashIndex = sections.findIndex((item) => item.id === hash);
      if (hashIndex >= 0) setIndex(hashIndex);
    };
    onHashChange();
    window.addEventListener("hashchange", onHashChange);
    return () => window.removeEventListener("hashchange", onHashChange);
  }, []);

  const audioRef = useRef<HTMLAudioElement>(null);

  useEffect(() => {
    if (section.audio && audioRef.current) {
      audioRef.current.src = section.audio;
      audioRef.current.play().catch(e => console.log("Audio autoplay prevented", e));
    }
  }, [section.audio]);

  return (
    <main className="grid h-dvh w-screen place-items-center overflow-hidden bg-[#111]">
      <div className="relative aspect-video w-[min(100vw,177.7778dvh)] max-w-[1920px] overflow-hidden bg-white shadow-2xl">
        <AnimatePresence mode="wait">
          <motion.div
            key={section.id}
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            transition={{ duration: 0.6 }}
            className={`absolute inset-0 ${sceneStyles[section.scene].bg} ${sceneStyles[section.scene].text}`}
          >
            <StageBackdrop scene={section.scene} />
            <Header section={section} index={index} />
            
            <div className="absolute inset-0 z-10 pt-[60px] pb-[40px]">
              <Scene section={section} />
            </div>

            <Footer index={index} onSelect={go} />
          </motion.div>
        </AnimatePresence>

        {/* Audio Engine */}
        <audio ref={audioRef} className="hidden" />
      </div>
    </main>
  );
}

function StageBackdrop({ scene }: { scene: StageSection["scene"] }) {
  const isDark = sceneStyles[scene].isDark;
  return (
    <div className="absolute inset-0 overflow-hidden pointer-events-none">
      <div className={`absolute inset-0 opacity-[0.03] magazine-grid ${isDark ? 'invert' : ''}`} />
      <motion.div 
        animate={{ 
          scale: [1, 1.1, 1],
          opacity: [0.3, 0.4, 0.3],
          x: [0, 20, 0]
        }}
        transition={{ duration: 15, repeat: Infinity, ease: "easeInOut" }}
        className="absolute -left-[10%] -top-[10%] h-[60%] w-[60%] rounded-full bg-gradient-to-br from-[#d7e6d1]/20 to-transparent blur-[120px]" 
      />
      <motion.div 
        animate={{ 
          scale: [1, 1.2, 1],
          opacity: [0.2, 0.3, 0.2],
          x: [0, -30, 0]
        }}
        transition={{ duration: 18, repeat: Infinity, ease: "easeInOut" }}
        className="absolute -right-[10%] -bottom-[10%] h-[50%] w-[50%] rounded-full bg-gradient-to-tr from-[#efe2c8]/30 to-transparent blur-[100px]" 
      />
    </div>
  );
}

function Header({ section, index }: { section: StageSection; index: number }) {
  const isDark = sceneStyles[section.scene].isDark;
  const Icon = sceneIcons[section.scene];
  
  return (
    <header className="absolute left-0 right-0 top-0 z-30 flex h-[100px] items-center justify-between px-16">
      <div className="flex items-center gap-6">
        <motion.div 
          initial={{ rotate: -10, scale: 0.8 }}
          animate={{ rotate: 0, scale: 1 }}
          className={`grid h-14 w-14 place-items-center rounded-2xl ${isDark ? 'bg-white/10 text-white' : 'bg-[#1c221e] text-white'} shadow-xl`}
        >
          <Icon size={24} />
        </motion.div>
        <div className={isDark ? 'text-white/60' : 'text-[#1c221e]/60'}>
          <div className="font-serif italic text-lg leading-none mb-1">Chapter {String(index + 1).padStart(2, '0')}</div>
          <div className="text-[11px] font-bold tracking-[0.2em] uppercase">{section.time}</div>
        </div>
      </div>
      
      <div className="flex items-center gap-12">
        <div className={`text-right ${isDark ? 'text-white/40' : 'text-[#1c221e]/40'}`}>
          <div className="text-[10px] font-black tracking-[0.3em] uppercase">Documentary</div>
          <div className="text-[12px] font-medium">Shiguang Presentation Stage</div>
        </div>
        <div className={`h-12 w-[1px] ${isDark ? 'bg-white/10' : 'bg-[#1c221e]/10'}`} />
        <div className={`text-3xl font-serif italic ${isDark ? 'text-white' : 'text-[#1c221e]'}`}>
          {String(index + 1).padStart(2, "0")}<span className="mx-2 opacity-20">/</span>{sections.length}
        </div>
      </div>
    </header>
  );
}

function Scene({ section }: { section: StageSection }) {
  const components: Record<StageSection["scene"], ComponentType<{ section: StageSection }>> = {
    opening: OpeningScene,
    chat: HomeScene,
    person: ProfileScene,
    dynamic: RecognitionScene,
    starmap: NutritionScene,
    suggestions: AiScene,
    supplementary: PhotoScene,
    closing: TechScene
  };
  
  const SceneComponent = components[section.scene];
  return <SceneComponent section={section} />;
}

// --- Scene Implementations ---

function OpeningScene({ section }: { section: StageSection }) {
  const proof = useProofAsset(section);
  const styles = sceneStyles[section.scene];

  return (
    <div className="relative h-full grid grid-cols-[0.9fr_1.1fr] gap-12 items-center px-24">
      <div className="z-20 pl-12">
        <MagazineLabel className={`mb-4 ${styles.isDark ? 'opacity-40' : ''}`}>Introducing The Future</MagazineLabel>
        <HeroTitle className={`mb-6 ${styles.accent}`}>{section.title}</HeroTitle>
        <motion.p 
          initial={{ opacity: 0, x: -20 }}
          animate={{ opacity: 1, x: 0 }}
          transition={{ delay: 0.4 }}
          className="text-4xl font-serif italic text-[#4f5c52] leading-[1.3] max-w-[540px]"
        >
          {section.subtitle}
        </motion.p>
        
        <div className="mt-10 flex flex-wrap gap-4 max-w-[500px]">
          {section.callouts.map((item, i) => (
            <FeatureTag key={item} className="bg-white/80">{item}</FeatureTag>
          ))}
        </div>
      </div>
      
      <div className="relative h-full flex items-center justify-center pr-12">
        <PhoneMockup asset={proof} src={usableSrc(proof)} size="lg" delay={0.2} />
        
        {/* Background Decorative Element */}
        <div className={`absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[550px] h-[550px] rounded-full border ${styles.isDark ? 'border-white/10' : 'border-black/5'} -z-10`} />
      </div>
    </div>
  );
}

function HomeScene({ section }: { section: StageSection }) {
  const proof = useProofAsset(section);
  const styles = sceneStyles[section.scene];

  return (
    <div className="h-full grid grid-cols-[1fr_500px] gap-12 px-24 items-center">
      <div className="relative flex justify-center">
        <PhoneMockup asset={proof} src={usableSrc(proof)} size="lg" />
        <FocusCallout className="left-[5%] top-[15%]" label="智能提醒 · Smart Hint" delay={0.4} />
        <FocusCallout className="right-[5%] top-[40%]" label="一键建议 · AI Suggestion" delay={0.6} />
        <FocusCallout className="bottom-[10%] left-[10%]" label="记忆星图 · Memory StarMap" delay={0.8} />
      </div>
      
      <div className="space-y-10">
        <div>
          <MagazineLabel className={`mb-4 ${styles.isDark ? 'opacity-40' : ''}`}>Native Integration</MagazineLabel>
          <h2 className={`text-6xl font-medium mb-4 leading-tight ${styles.accent}`}>{section.title}</h2>
          <p className={`text-xl leading-relaxed ${styles.isDark ? 'text-white/60' : 'text-black/60'}`}>{section.subtitle}</p>
        </div>
        
        <div className="space-y-5">
          {section.steps.map((step, i) => (
            <div key={step.title} className="flex gap-6 items-start">
              <NumberBadge number={i + 1} />
              <div>
                <h4 className="text-xl font-bold mb-1">{step.title}</h4>
                <p className={`text-sm leading-6 ${styles.isDark ? 'text-white/40' : 'text-[#7a827b]'}`}>{step.body}</p>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

function PhotoScene({ section }: { section: StageSection }) {
  const proof = useProofAsset(section);
  const styles = sceneStyles[section.scene];

  return (
    <div className="h-full grid grid-cols-[500px_1fr] gap-20 px-24 items-center">
      <div className="space-y-8">
        <MagazineLabel className={`mb-2 ${styles.isDark ? 'opacity-40' : ''}`}>Scenario Adaptability</MagazineLabel>
        <HeroTitle className={`text-5xl tracking-tight mb-4 ${styles.accent}`}>{section.title}</HeroTitle>
        <p className={`text-2xl font-serif italic ${styles.isDark ? 'text-white/60' : 'text-black/60'}`}>{section.subtitle}</p>
        
        <SpatialCard className="bg-[#fdfcfb] p-6">
          <div className="space-y-6">
            {section.steps.map((step, i) => (
              <div key={step.title} className="group flex gap-5">
                <div className="h-10 w-10 rounded-full border border-[#d8decf] flex items-center justify-center text-xs font-black group-hover:bg-[#654e3f] group-hover:text-white transition-colors">
                  {i + 1}
                </div>
                <div>
                  <div className="text-[10px] font-black tracking-widest uppercase text-[#654e3f]/60 mb-1">{step.label}</div>
                  <div className="text-lg font-bold">{step.title}</div>
                </div>
              </div>
            ))}
          </div>
        </SpatialCard>
      </div>

      <div className="relative flex justify-center h-full items-center">
        <PhoneMockup asset={proof} src={usableSrc(proof)} size="lg" />
        
        {/* Animated Scanning Line */}
        <motion.div 
          animate={{ top: ["20%", "80%", "20%"] }}
          transition={{ duration: 4, repeat: Infinity, ease: "easeInOut" }}
          className="absolute left-[20%] right-[20%] h-[2px] bg-gradient-to-r from-transparent via-[#654e3f]/40 to-transparent z-30 pointer-events-none" 
        />
      </div>
    </div>
  );
}

function MultimodalScene({ section }: { section: StageSection }) {
  const proof = useProofAsset(section);
  const styles = sceneStyles[section.scene];

  return (
    <div className="h-full grid grid-cols-[1fr_500px] gap-12 px-24 items-center">
      <div className="relative h-full flex items-center justify-center">
        <PhoneMockup asset={proof} src={usableSrc(proof)} size="lg" />
        
        <OrbitCard className="left-0 top-[15%] w-48" icon={Camera} title="Vision" body="Visual Context" delay={0.2} />
        <OrbitCard className="right-0 top-[35%] w-48" icon={MessageCircle} title="Voice" body="Audio Intent" delay={0.4} />
        <OrbitCard className="left-10 bottom-[15%] w-48" icon={Utensils} title="Text" body="Refined Specs" delay={0.6} />
      </div>

      <div className="space-y-10">
        <MagazineLabel className={`mb-4 ${styles.isDark ? 'opacity-40' : ''}`}>Input Diversity</MagazineLabel>
        <h2 className={`text-6xl font-medium leading-tight ${styles.accent}`}>{section.title}</h2>
        <p className={`text-xl leading-relaxed ${styles.isDark ? 'text-white/60' : 'text-black/60'}`}>{section.subtitle}</p>
        
        <div className="grid grid-cols-1 gap-4">
          <InfoCard label="Judge Focus" content={section.judgeFocus} color="#3f5165" />
          <InfoCard label="System Feedback" content={section.feedback} color="#3f5165" />
        </div>
      </div>
    </div>
  );
}

function RecognitionScene({ section }: { section: StageSection }) {
  const proof = useProofAsset(section);
  const styles = sceneStyles[section.scene];

  return (
    <div className="h-full grid grid-cols-[380px_1fr_420px] gap-8 px-20 items-center">
      {/* Left: Narrative */}
      <div className="space-y-8 z-20">
        <MagazineLabel className={`mb-2 ${styles.isDark ? 'opacity-40' : ''}`}>Deep Perception</MagazineLabel>
        <h2 className={`text-5xl font-medium leading-[1.1] ${styles.accent}`}>{section.title}</h2>
        <p className={`text-lg leading-relaxed ${styles.isDark ? 'text-white/60' : 'text-black/60'}`}>{section.subtitle}</p>
        
        <div className="space-y-4">
          {section.steps.slice(0, 2).map((step, i) => (
            <motion.div 
              key={step.title}
              initial={{ opacity: 0, x: -20 }}
              animate={{ opacity: 1, x: 0 }}
              transition={{ delay: i * 0.1 }}
              className={`p-5 rounded-2xl ${styles.isDark ? 'bg-white/5 border-white/10' : 'bg-white/60 border-[#f2e6e6]'} backdrop-blur-sm border`}
            >
              <div className={`text-[10px] font-black uppercase tracking-widest mb-1 ${styles.isDark ? 'text-white/40' : 'text-[#653f3f]/50'}`}>{step.label}</div>
              <div className="text-lg font-bold">{step.title}</div>
            </motion.div>
          ))}
        </div>
      </div>

      {/* Center: Hero Phone */}
      <div className="relative flex items-center justify-center z-10">
        <PhoneMockup asset={proof} src={usableSrc(proof)} size="lg" />
        {/* Background Aura */}
        <div className="absolute inset-0 bg-[#653f3f]/5 blur-[100px] rounded-full -z-10" />
      </div>

      {/* Right: Metrics Card */}
      <motion.div 
        initial={{ opacity: 0, scale: 0.9, x: 30 }}
        animate={{ opacity: 1, scale: 1, x: 0 }}
        transition={{ delay: 0.3, duration: 0.8 }}
        className="premium-glass rounded-[40px] p-8 space-y-6 z-20 shadow-2xl"
      >
        <div className="flex justify-between items-center mb-2">
          <span className="text-[10px] font-black tracking-[0.2em] uppercase opacity-40">Extracted Metrics</span>
          <div className="px-3 py-1 rounded-full bg-[#653f3f] text-white text-[10px] font-bold">LIVE</div>
        </div>
        
        <div className="grid grid-cols-2 gap-x-6 gap-y-5">
          {section.callouts.map((item, i) => (
            <div key={item} className="space-y-1">
              <div className={`text-[10px] font-bold uppercase tracking-wider ${styles.isDark ? 'text-white/30' : 'text-[#653f3f]/40'}`}>Field</div>
              <div className={`text-xl font-serif italic border-b pb-1 ${styles.isDark ? 'border-white/10' : 'border-[#f2e6e6]'}`}>{item}</div>
            </div>
          ))}
        </div>
        
        <div className="pt-4 mt-2">
          <div className="p-4 rounded-xl bg-[#653f3f]/5 border border-[#653f5b]/10">
            <div className="text-[10px] font-bold text-[#653f3f]/60 uppercase tracking-widest mb-1">Status</div>
            <div className="text-sm font-bold">Waiting for user confirmation...</div>
          </div>
        </div>
      </motion.div>
    </div>
  );
}

function NutritionScene({ section }: { section: StageSection }) {
  const proof = useProofAsset(section);
  const styles = sceneStyles[section.scene];

  return (
    <div className="h-full grid grid-cols-[420px_1fr_400px] gap-12 px-20 items-center">
      {/* Left: Content */}
      <div className="space-y-10 z-20">
        <MagazineLabel className={`mb-2 ${styles.isDark ? 'opacity-40' : ''}`}>Value Loop</MagazineLabel>
        <HeroTitle className={`text-6xl leading-[0.95] ${styles.accent}`}>{section.title}</HeroTitle>
        <p className={`text-xl ${styles.isDark ? 'text-white/60' : 'text-black/60'} italic font-serif leading-relaxed max-w-[380px]`}>{section.subtitle}</p>
        
        <div className={`space-y-6 pt-10 border-t ${styles.isDark ? 'border-white/10' : 'border-[#f2e6ee]'}`}>
          <div className="flex gap-4 group">
            <div className={`h-10 w-10 shrink-0 rounded-xl ${styles.isDark ? 'bg-white/10' : 'bg-[#f2e6ee]'} flex items-center justify-center ${styles.accent} group-hover:scale-110 transition-transform`}>
              <HeartPulse size={20} />
            </div>
            <div className="space-y-1">
              <div className="text-[10px] font-black uppercase tracking-widest opacity-40">User Action</div>
              <p className={`text-sm font-bold leading-snug ${styles.isDark ? 'text-white/80' : 'text-[#1c221e]'}`}>{section.action}</p>
            </div>
          </div>
          <div className="flex gap-4 group">
            <div className={`h-10 w-10 shrink-0 rounded-xl ${styles.isDark ? 'bg-white/10' : 'bg-[#e6f2ee]'} flex items-center justify-center ${styles.accent} group-hover:scale-110 transition-transform`}>
              <CheckCircle2 size={20} />
            </div>
            <div className="space-y-1">
              <div className="text-[10px] font-black uppercase tracking-widest opacity-40">System Feedback</div>
              <p className={`text-sm font-bold leading-snug ${styles.isDark ? 'text-white/80' : 'text-[#1c221e]'}`}>{section.feedback}</p>
            </div>
          </div>
        </div>
      </div>

      {/* Center: Hero Phone */}
      <div className="relative flex justify-center z-10">
        <PhoneMockup asset={proof} src={usableSrc(proof)} size="lg" />
        <div className="absolute inset-0 bg-[#653f5b]/5 blur-[120px] rounded-full -z-10" />
      </div>

      {/* Right: Data Flow Viz */}
      <div className="z-20">
        <DataStreamViz section={section} styles={styles} />
      </div>
    </div>
  );
}

function AiScene({ section }: { section: StageSection }) {
  const proof = useProofAsset(section);
  const styles = sceneStyles[section.scene];

  return (
    <div className="h-full grid grid-cols-[420px_1fr_400px] gap-10 px-20 items-center">
      {/* Left: Narrative */}
      <div className="space-y-8 z-20">
        <MagazineLabel className={`mb-2 ${styles.isDark ? 'opacity-40' : ''}`}>Action Engine</MagazineLabel>
        <h2 className={`text-6xl font-medium tracking-tight leading-[1.05] ${styles.accent}`}>{section.title}</h2>
        <p className={`text-xl leading-relaxed max-w-[380px] ${styles.isDark ? 'text-white/60' : 'text-black/60'}`}>{section.subtitle}</p>
        
        <SpatialCard className="p-6 bg-white/60">
          <div className="text-[10px] font-black tracking-[0.2em] uppercase opacity-30 mb-4">Expertise Stack</div>
          <div className="space-y-3">
            {section.callouts.map(item => (
              <div key={item} className={`flex items-center gap-4 text-lg font-bold ${styles.isDark ? 'text-white/80' : 'text-[#3f3f65]'}`}>
                <div className={`h-2 w-2 rounded-full ${styles.isDark ? 'bg-white/20' : 'bg-[#3f3f65]/30'}`} />
                {item}
              </div>
            ))}
          </div>
        </SpatialCard>
      </div>

      {/* Center: Hero Phone */}
      <div className="relative flex justify-center z-10">
        <PhoneMockup asset={proof} src={usableSrc(proof)} size="lg" />
        <div className="absolute inset-0 bg-[#3f3f65]/5 blur-[100px] rounded-full -z-10" />
      </div>

      {/* Right: Capability Cards */}
      <div className="space-y-5 z-20">
        {section.steps.map((step, i) => (
          <motion.div
            key={step.title}
            initial={{ opacity: 0, x: 20 }}
            animate={{ opacity: 1, x: 0 }}
            transition={{ delay: i * 0.15 + 0.3 }}
            className="premium-glass p-6 rounded-[30px] border border-[#3f3f65]/5 shadow-lg group"
          >
            <div className="flex items-center gap-4 mb-3">
              <div className={`h-10 w-10 rounded-2xl flex items-center justify-center transition-colors ${styles.isDark ? 'bg-white/10 text-white group-hover:bg-white group-hover:text-black' : 'bg-[#f2f2f7] text-[#3f3f65] group-hover:bg-[#3f3f65] group-hover:text-white'}`}>
                {i === 0 ? <Bot size={20} /> : i === 1 ? <Utensils size={20} /> : <Droplets size={20} />}
              </div>
              <div className={`text-[10px] font-black tracking-widest uppercase ${styles.isDark ? 'text-white/40' : 'text-[#3f3f65]/40'}`}>{step.label}</div>
            </div>
            <h4 className="text-lg font-bold mb-1">{step.title}</h4>
            <p className={`text-xs leading-relaxed ${styles.isDark ? 'text-white/60' : 'text-[#3f3f65]/60'}`}>{step.body}</p>
          </motion.div>
        ))}
      </div>
    </div>
  );
}

function GrowthScene({ section }: { section: StageSection }) {
  const proof = useProofAsset(section);
  const stages = ["U1-stage-1", "U1-stage-2", "U1-stage-3"].map(getAsset).filter(Boolean) as MediaAsset[];

  return (
    <div className="h-full grid grid-cols-[1fr_500px] gap-12 px-24 items-center">
      <div className="relative flex justify-center">
        <PhoneMockup asset={proof} src={usableSrc(proof)} size="lg" />
        
        {/* Growth Rings */}
        <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-full h-full -z-10 pointer-events-none">
          {[0, 1, 2].map(i => (
            <motion.div
              key={i}
              animate={{ scale: [1, 1.1, 1], opacity: [0.05, 0.1, 0.05] }}
              transition={{ duration: 5 + i * 2, repeat: Infinity, ease: "easeInOut" }}
              className="absolute inset-0 rounded-full border border-[#65653f]"
              style={{ margin: `${i * 100}px` }}
            />
          ))}
        </div>
      </div>

      <div className="space-y-10">
        <MagazineLabel className="mb-2">Gamification Strategy</MagazineLabel>
        <h2 className="text-6xl font-medium leading-tight mb-6">{section.title}</h2>
        
        <div className="grid grid-cols-3 gap-4 mb-8">
          {stages.map((asset, i) => (
            <motion.div
              key={asset.id}
              whileHover={{ y: -5, scale: 1.05 }}
              className="aspect-square rounded-3xl bg-white border border-[#f2f2e6] p-4 flex items-center justify-center shadow-sm"
            >
              <img src={asset.path} alt={asset.title} className="max-h-full object-contain" />
            </motion.div>
          ))}
        </div>

        <SpatialCard className="p-8">
          <div className="space-y-5">
            {section.steps.map((step, i) => (
              <div key={step.title} className="flex gap-5">
                <div className="text-2xl font-serif italic text-[#65653f]/30">{i + 1}</div>
                <div>
                  <div className="text-lg font-bold">{step.title}</div>
                  <p className="text-sm text-[#82827a]">{step.body}</p>
                </div>
              </div>
            ))}
          </div>
        </SpatialCard>
      </div>
    </div>
  );
}

function ProfileScene({ section }: { section: StageSection }) {
  const proof = useProofAsset(section);
  const styles = sceneStyles[section.scene];

  return (
    <div className="h-full grid grid-cols-[420px_1fr_400px] gap-12 px-20 items-center">
      <div className="space-y-8 z-20">
        <MagazineLabel className={`mb-2 ${styles.isDark ? 'opacity-40' : ''}`}>Relationship Hub</MagazineLabel>
        <HeroTitle className={`text-6xl ${styles.accent}`}>{section.title}</HeroTitle>
        <p className={`text-xl font-serif italic ${styles.isDark ? 'text-white/60' : 'text-black/60'}`}>{section.subtitle}</p>
        
        <div className="grid grid-cols-2 gap-4">
          {section.callouts.map((tag, i) => (
            <motion.div
              key={tag}
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: i * 0.1 }}
              className={`px-4 py-3 rounded-2xl border text-sm font-bold shadow-sm ${styles.isDark ? 'bg-white/5 border-white/10 text-white/80' : 'bg-white border-[#e6f2ee] text-[#3f6551]'}`}
            >
              {tag}
            </motion.div>
          ))}
        </div>
      </div>

      <div className="relative flex justify-center z-10">
        <PhoneMockup asset={proof} src={usableSrc(proof)} size="lg" />
        <div className="absolute inset-0 bg-[#3f6551]/5 blur-[120px] rounded-full -z-10" />
      </div>

      <div className="space-y-6 z-20">
        {section.steps.map((step, i) => (
          <motion.div
            key={step.title}
            initial={{ opacity: 0, x: 20 }}
            animate={{ opacity: 1, x: 0 }}
            transition={{ delay: i * 0.1 + 0.4 }}
            className="premium-glass p-6 rounded-[30px] border border-[#3f6551]/5 shadow-xl group"
          >
            <div className="flex items-center gap-4 mb-3">
              <div className={`h-10 w-10 rounded-2xl flex items-center justify-center transition-colors ${styles.isDark ? 'bg-white/10 text-white group-hover:bg-white group-hover:text-black' : 'bg-[#f2f7f5] text-[#3f6551] group-hover:bg-[#3f6551] group-hover:text-white'}`}>
                {i === 0 ? <Activity size={20} /> : i === 1 ? <Target size={20} /> : <Trophy size={20} />}
              </div>
              <div className={`text-[10px] font-black uppercase tracking-widest ${styles.isDark ? 'text-white/40' : 'opacity-40'}`}>{step.label}</div>
            </div>
            <h4 className="text-xl font-bold mb-1">{step.title}</h4>
            <p className={`text-sm leading-relaxed ${styles.isDark ? 'text-white/60' : 'text-[#3f6551]/60'}`}>{step.body}</p>
          </motion.div>
        ))}
      </div>
    </div>
  );
}

function TechScene({ section }: { section: StageSection }) {
  const styles = sceneStyles[section.scene];

  return (
    <div className="h-full relative flex flex-col items-center justify-center px-32 overflow-hidden bg-[#fffcf9]">
      {/* Background - Atmospheric Warmth */}
      <div className="absolute inset-0 -z-10 overflow-hidden">
        <motion.div
          animate={{ 
            scale: [1, 1.15, 1],
            opacity: [0.1, 0.2, 0.15]
          }}
          transition={{ duration: 12, repeat: Infinity, ease: "easeInOut" }}
          className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[1200px] h-[1200px] bg-[#d35400]/10 blur-[200px] rounded-full"
        />
        <div className="absolute inset-0 bg-[url('https://www.transparenttextures.com/patterns/pinstriped-suit.png')] opacity-[0.02] pointer-events-none" />
      </div>

      {/* Main Content - Absolute Vertical Center */}
      <div className="relative z-10 w-full max-w-[1200px] flex flex-col items-center translate-y-[-20px]">
        {/* Top Meta Label */}
        <motion.div
          initial={{ opacity: 0, y: -20 }}
          animate={{ opacity: 1, y: 0 }}
          className="mb-16 flex items-center gap-6"
        >
          <div className="h-[1px] w-12 bg-[#d35400]/30" />
          <span className="text-[10px] font-black text-[#d35400] uppercase tracking-[1em]">The Art of Connection</span>
          <div className="h-[1px] w-12 bg-[#d35400]/30" />
        </motion.div>

        {/* Hero Title Cluster */}
        <motion.div
          initial={{ opacity: 0, scale: 0.95 }}
          animate={{ opacity: 1, scale: 1 }}
          transition={{ duration: 1, ease: [0.16, 1, 0.3, 1] }}
          className="text-center space-y-10 mb-28"
        >
          <h2 className="text-[120px] leading-[0.9] font-black text-[#d35400] tracking-tighter">
            让每一份记忆 <br />
            <span className="italic font-serif text-[#4a3f35] opacity-90 text-[110px]">都有温度</span>
          </h2>
          
          <p className="text-3xl font-serif italic text-[#8e7e6f] max-w-[800px] mx-auto opacity-70 leading-relaxed pt-4">
            {section.subtitle}
          </p>
        </motion.div>

        {/* 3 Core Values - Balanced Spread */}
        <div className="grid grid-cols-3 gap-0 w-full border-y border-[#d35400]/10 py-6">
          {section.callouts.map((tag, i) => {
            const Icon = i === 0 ? HeartPulse : i === 1 ? Sparkles : ShieldCheck;
            return (
              <motion.div
                key={tag}
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: 0.4 + i * 0.1 }}
                className={`flex flex-col items-center py-10 px-8 ${i < 2 ? 'border-r border-[#d35400]/5' : ''} group`}
              >
                <div className="h-16 w-16 rounded-full bg-white shadow-md flex items-center justify-center text-[#d35400] mb-6 group-hover:bg-[#d35400] group-hover:text-white transition-all duration-500">
                  <Icon size={32} />
                </div>
                <div className="text-2xl font-black text-[#4a3f35] tracking-tight">{tag}</div>
                <div className="mt-2 text-[9px] font-black text-[#d35400]/40 uppercase tracking-widest">Core Principle</div>
              </motion.div>
            );
          })}
        </div>
      </div>

      {/* Centered Footnote Signature */}
      <div className="absolute bottom-16 left-0 right-0 flex flex-col items-center gap-6 opacity-30">
        <div className="h-[1px] w-24 bg-[#d35400]/30" />
        <div className="text-[9px] font-black text-[#d35400] uppercase tracking-[0.6em] flex items-center gap-4">
          <span>QQ Zhiyou Agent</span>
          <span className="h-1 w-1 bg-[#d35400] rounded-full" />
          <span>Establishing Warmth</span>
          <span className="h-1 w-1 bg-[#d35400] rounded-full" />
          <span>Since 2026</span>
        </div>
      </div>
    </div>
  );
}

// --- Helper Components ---

function InfoCard({ label, content, color }: { label: string; content: string; color: string }) {
  return (
    <div className="p-6 rounded-[28px] bg-white border border-[#e6edf2] shadow-sm">
      <div className="text-[10px] font-black uppercase tracking-widest mb-2" style={{ color: `${color}80` }}>{label}</div>
      <p className="text-[15px] font-medium leading-relaxed">{content}</p>
    </div>
  );
}

function OrbitCard({ className, icon: Icon, title, body, delay }: { className: string; icon: any; title: string; body: string; delay: number }) {
  return (
    <motion.div
      initial={{ opacity: 0, scale: 0.8, y: 20 }}
      animate={{ opacity: 1, scale: 1, y: 0 }}
      transition={{ duration: 0.8, delay, ease: [0.16, 1, 0.3, 1] }}
      className={`absolute ${className} premium-glass p-6 rounded-[30px] text-center hover:scale-105 transition-transform cursor-default`}
    >
      <div className="h-12 w-12 rounded-2xl bg-white/50 flex items-center justify-center mx-auto mb-4 shadow-sm text-[#3f5165]">
        <Icon size={24} />
      </div>
      <h4 className="text-xl font-bold mb-1">{title}</h4>
      <p className="text-xs text-black/40 font-bold uppercase tracking-wider">{body}</p>
    </motion.div>
  );
}

function DataStreamViz({ section, styles }: { section: StageSection; styles: any }) {
  return (
    <motion.div 
      initial={{ opacity: 0, scale: 0.9, x: 40 }}
      animate={{ opacity: 1, scale: 1, x: 0 }}
      transition={{ delay: 0.4, duration: 1 }}
      className={`premium-glass p-8 rounded-[40px] space-y-6 shadow-2xl ${styles.isDark ? 'bg-white/5 border-white/10' : 'bg-white/60'}`}
    >
      <div className={`text-[10px] font-black tracking-[0.2em] uppercase ${styles.isDark ? 'text-white/40' : 'opacity-40'}`}>Syncing Intelligence</div>
      <div className="space-y-4">
        {section.steps.map((step, i) => (
          <div key={step.title} className="flex items-center gap-5 group">
            <div className={`h-10 w-10 shrink-0 rounded-full border ${styles.isDark ? 'border-white/20' : 'border-black/10'} flex items-center justify-center text-sm font-bold group-hover:bg-white group-hover:text-black transition-colors`}>
              {i + 1}
            </div>
            <div>
              <div className={`text-lg font-bold leading-tight ${styles.isDark ? 'text-white' : 'text-black'}`}>{step.title}</div>
              <div className={`text-[11px] font-medium uppercase tracking-wide ${styles.isDark ? 'text-white/40' : 'text-black/40'}`}>{step.body}</div>
            </div>
          </div>
        ))}
      </div>
      
      {/* Decorative pulse */}
      <div className={`h-1 w-full rounded-full overflow-hidden ${styles.isDark ? 'bg-white/10' : 'bg-black/5'}`}>
        <motion.div 
          animate={{ x: ["-100%", "100%"] }}
          transition={{ duration: 3, repeat: Infinity, ease: "linear" }}
          className={`h-full w-1/3 ${styles.isDark ? 'bg-[#4fd1c5]' : 'bg-black/20'}`} 
        />
      </div>
    </motion.div>
  );
}

function FocusCallout({ className, label, delay }: { className: string; label: string; delay: number }) {
  return (
    <motion.div
      initial={{ opacity: 0, scale: 0.8, y: 10 }}
      animate={{ opacity: 1, scale: 1, y: 0 }}
      transition={{ duration: 0.6, delay }}
      className={`absolute ${className} z-30 px-6 py-3 rounded-full bg-white/90 backdrop-blur-md shadow-xl border border-[#d8decf] flex items-center gap-3`}
    >
      <div className="h-2 w-2 rounded-full bg-[#3f6546]" />
      <span className="text-xs font-bold tracking-wider uppercase text-[#3f6546]">{label}</span>
    </motion.div>
  );
}

function Footer({ index, onSelect }: { index: number; onSelect: (next: number) => void }) {
  return (
    <footer className="absolute bottom-10 left-0 right-0 z-30 flex justify-center pointer-events-none">
      <div className="pointer-events-auto">
        <ProgressIndicator index={index} onSelect={onSelect} />
      </div>
    </footer>
  );
}

function useProofAsset(section: StageSection) {
  return useMemo(() => {
    const proof = getAsset(section.proofAsset);
    if (proof?.status === "ready") return proof;
    return getAsset(section.fallbackAsset) ?? proof;
  }, [section.fallbackAsset, section.proofAsset]);
}

function usableSrc(asset?: MediaAsset) {
  return asset?.status === "ready" ? asset.path : undefined;
}

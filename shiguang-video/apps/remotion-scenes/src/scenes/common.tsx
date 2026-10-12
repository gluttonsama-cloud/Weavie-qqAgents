import React from "react";
import {interpolate, spring, useCurrentFrame, useVideoConfig} from "remotion";

export const palette = {
  paper: "#f7f4ee",
  ink: "#263028",
  muted: "#7a827b",
  sage: "#6f9a74",
  sageSoft: "#dcebdd",
  white: "rgba(255,255,255,0.68)"
};

export function Card({
  children,
  style
}: {
  children: React.ReactNode;
  style?: React.CSSProperties;
}) {
  return (
    <div
      style={{
        border: "1px solid rgba(255,255,255,0.74)",
        borderRadius: 34,
        background: "rgba(255,255,255,0.58)",
        boxShadow: "0 28px 90px rgba(45,64,51,0.13)",
        padding: 34,
        backdropFilter: "blur(22px)",
        ...style
      }}
    >
      {children}
    </div>
  );
}

export function SceneBackground() {
  return (
    <div
      style={{
        position: "absolute",
        inset: 0,
        background:
          "radial-gradient(circle at 72% 18%, rgba(169,201,170,0.24), transparent 32%), linear-gradient(135deg,#faf8f3 0%,#f3f0e9 100%)"
      }}
    />
  );
}

export function useEntrance(delayFrames: number) {
  const frame = useCurrentFrame();
  const {fps} = useVideoConfig();
  const progress = spring({
    frame: frame - delayFrames,
    fps,
    config: {damping: 18, stiffness: 90}
  });
  return {
    opacity: interpolate(progress, [0, 1], [0, 1]),
    transform: `translateY(${interpolate(progress, [0, 1], [42, 0])}px) scale(${interpolate(progress, [0, 1], [0.97, 1])})`
  };
}

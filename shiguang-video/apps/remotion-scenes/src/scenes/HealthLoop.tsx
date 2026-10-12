import React from "react";
import {AbsoluteFill, interpolate, useCurrentFrame} from "remotion";
import {Card, palette, SceneBackground, useEntrance} from "./common";

const nodes = ["记录饮食", "营养分析", "个性化建议", "宠物激励", "周期复盘"];

export function HealthLoop() {
  const frame = useCurrentFrame();
  const angle = interpolate(frame, [0, 180], [0, 360]);

  return (
    <AbsoluteFill style={{fontFamily: "Inter, Microsoft YaHei, sans-serif", color: palette.ink}}>
      <SceneBackground />
      <div style={{position: "absolute", left: 120, top: 110, width: 650}}>
        <div style={{fontSize: 18, letterSpacing: 6, color: palette.sage, fontWeight: 700}}>HEALTH LOOP</div>
        <div style={{marginTop: 22, fontSize: 70, lineHeight: 1.04, fontWeight: 700}}>把一次记录变成长期动力</div>
        <div style={{marginTop: 18, fontSize: 32, color: palette.muted, lineHeight: 1.42}}>
          食光管家把健康行为拆成可完成的小动作，并用宠物成长持续反馈。
        </div>
      </div>
      <div style={{position: "absolute", right: 220, top: 170, width: 760, height: 760}}>
        <div
          style={{
            position: "absolute",
            inset: 80,
            border: "2px solid rgba(111,154,116,0.32)",
            borderRadius: "50%",
            transform: `rotate(${angle}deg)`
          }}
        />
        {nodes.map((node, index) => {
          const theta = (Math.PI * 2 * index) / nodes.length - Math.PI / 2;
          const x = 380 + Math.cos(theta) * 300 - 130;
          const y = 380 + Math.sin(theta) * 300 - 72;
          return (
            <div key={node} style={{position: "absolute", left: x, top: y, width: 260, ...useEntrance(index * 10)}}>
              <Card style={{textAlign: "center", padding: 26}}>
                <div style={{fontSize: 25, fontWeight: 700}}>{node}</div>
                <div style={{marginTop: 10, fontSize: 16, color: palette.sage}}>Step {index + 1}</div>
              </Card>
            </div>
          );
        })}
        <Card
          style={{
            position: "absolute",
            left: 230,
            top: 255,
            width: 300,
            height: 250,
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
            textAlign: "center"
          }}
        >
          <div>
            <div style={{fontSize: 46, fontWeight: 800}}>食光管家</div>
            <div style={{marginTop: 14, fontSize: 20, color: palette.muted}}>记录 - 分析 - 建议 - 激励</div>
          </div>
        </Card>
      </div>
    </AbsoluteFill>
  );
}

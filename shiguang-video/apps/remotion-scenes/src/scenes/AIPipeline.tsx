import React from "react";
import {AbsoluteFill} from "remotion";
import {Card, palette, SceneBackground, useEntrance} from "./common";

const steps = [
  ["Flutter", "用户问题 / 饮食记录"],
  ["FastAPI", "会话接口与业务校验"],
  ["Focus Router", "判断趋势、推荐、记录或问答"],
  ["Retriever", "检索档案、摄入、目标、营养库"],
  ["ToolHub", "白名单工具执行与审计"],
  ["Supabase", "记录、积分、宠物、ai_tool_calls"]
];

export function AIPipeline() {
  return (
    <AbsoluteFill style={{fontFamily: "Inter, Microsoft YaHei, sans-serif", color: palette.ink}}>
      <SceneBackground />
      <div style={{position: "absolute", left: 120, top: 110}}>
        <div style={{fontSize: 18, letterSpacing: 6, color: palette.sage, fontWeight: 700}}>AGENTIC RAG</div>
        <div style={{marginTop: 22, fontSize: 70, lineHeight: 1.04, fontWeight: 700}}>AI 不只回答问题</div>
        <div style={{marginTop: 18, fontSize: 34, color: palette.muted}}>它会检索上下文，调用工具，并输出结构化卡片</div>
      </div>
      <div style={{position: "absolute", left: 120, right: 120, bottom: 150, display: "grid", gridTemplateColumns: "repeat(6, 1fr)", gap: 22}}>
        {steps.map(([title, body], index) => (
          <div key={title} style={useEntrance(index * 12)}>
            <Card style={{height: 290}}>
              <div style={{width: 54, height: 8, borderRadius: 99, background: palette.sageSoft}} />
              <div style={{marginTop: 28, fontSize: 31, fontWeight: 700}}>{title}</div>
              <div style={{marginTop: 20, fontSize: 20, lineHeight: 1.55, color: palette.muted}}>{body}</div>
            </Card>
          </div>
        ))}
      </div>
    </AbsoluteFill>
  );
}

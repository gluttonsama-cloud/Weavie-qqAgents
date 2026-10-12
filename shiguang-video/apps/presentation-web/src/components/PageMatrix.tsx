import {GlassCard} from "@/components/GlassCard";
import {CalendarCheck, ChartNoAxesCombined, MessageCircle, Sparkles, Store} from "lucide-react";

const pages = [
  {title: "首页", icon: Sparkles, body: "宠物陪伴、任务、营养看板"},
  {title: "记录", icon: CalendarCheck, body: "拍照、语音、文字低负担输入"},
  {title: "发现", icon: MessageCircle, body: "AI 对话、趋势、食谱、报告"},
  {title: "商城", icon: Store, body: "宠物进化、装扮、积分兑换"},
  {title: "我的", icon: ChartNoAxesCombined, body: "健康档案、周进度、成就"}
];

export function PageMatrix() {
  return (
    <div className="grid grid-cols-5 gap-4">
      {pages.map((page) => {
        const Icon = page.icon;
        return (
          <GlassCard key={page.title} className="h-[230px] rounded-[26px] p-5">
            <div className="mb-8 flex h-12 w-12 items-center justify-center rounded-2xl bg-sage-100 text-sage-700">
              <Icon size={24} />
            </div>
            <h3 className="text-2xl font-semibold text-ink">{page.title}</h3>
            <p className="mt-4 text-sm leading-6 text-muted">{page.body}</p>
          </GlassCard>
        );
      })}
    </div>
  );
}

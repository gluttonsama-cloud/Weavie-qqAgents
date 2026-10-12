import {motion} from "framer-motion";
import {GlassCard} from "@/components/GlassCard";

const layers = [
  {title: "Flutter 客户端", body: "首页、记录、发现、商城、我的五 Tab 体验"},
  {title: "FastAPI 后端", body: "鉴权、饮食记录、任务积分、AI 会话接口"},
  {title: "Agentic RAG", body: "意图路由、上下文检索、结构化卡片输出"},
  {title: "ToolHub", body: "记录饮水、记录餐食、今日分析、下一餐推荐"},
  {title: "Supabase 数据底座", body: "用户、记录、宠物、商城、工具调用审计"}
];

export function ArchitectureLayer() {
  return (
    <div className="grid w-full grid-cols-5 gap-4">
      {layers.map((layer, index) => (
        <motion.div
          key={layer.title}
          initial={{opacity: 0, y: 32}}
          animate={{opacity: 1, y: 0}}
          transition={{duration: 0.55, delay: index * 0.12}}
        >
          <GlassCard className="flex h-[360px] flex-col justify-between rounded-[26px] p-5">
            <div>
              <div className="mb-4 h-2 w-12 rounded-full bg-sage-300" />
              <h3 className="text-xl font-semibold leading-7 text-ink">{layer.title}</h3>
              <p className="mt-5 text-sm leading-7 text-muted">{layer.body}</p>
            </div>
            <div className="rounded-2xl bg-sage-50 px-4 py-3 text-xs font-medium text-sage-700">
              Layer {index + 1}
            </div>
          </GlassCard>
        </motion.div>
      ))}
    </div>
  );
}

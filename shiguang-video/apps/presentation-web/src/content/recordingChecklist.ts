export type RecordingTask = {
  id: string;
  title: string;
  route: string;
  duration: string;
  focus: string;
  filename: string;
  priority: "first" | "second";
};

export const recordingChecklist: RecordingTask[] = [
  {
    id: "R1",
    title: "首页陪伴总览",
    route: "打开 App -> 首页停留 -> 点击宠物 -> 出现问候气泡",
    duration: "12-15s",
    focus: "宠物、成长进度、今日任务、营养看板开头",
    filename: "R1-home-overview.mp4",
    priority: "first"
  },
  {
    id: "R2",
    title: "记录入口展开",
    route: "底部切到记录 -> 点击中心按钮 -> 展开拍照/语音/文字入口",
    duration: "10-12s",
    focus: "三种记录方式同时出现，动作不要太快",
    filename: "R2-record-entry.mp4",
    priority: "second"
  },
  {
    id: "R3",
    title: "拍照/相册识别",
    route: "记录页 -> 相册或拍照 -> 扫描态 -> 识别结果页",
    duration: "25-35s",
    focus: "扫描动效、菜品名、营养估算、GI、保存按钮",
    filename: "R3-recognition-flow.mp4",
    priority: "first"
  },
  {
    id: "R4",
    title: "保存记录",
    route: "识别结果页 -> 点击保存 -> 提示同步成功",
    duration: "12-18s",
    focus: "保存反馈、后端同步提示、本地 fallback 也可",
    filename: "R4-save-record.mp4",
    priority: "second"
  },
  {
    id: "R5",
    title: "看板更新",
    route: "保存后回首页 -> 展示营养看板和任务变化",
    duration: "12-18s",
    focus: "数据从记录流向首页，任务/经验变化可见",
    filename: "R5-dashboard-update.mp4",
    priority: "second"
  },
  {
    id: "R6",
    title: "AI 今日分析",
    route: "发现页 -> 输入“今天吃得怎么样” -> 等待 AI 回复",
    duration: "25-35s",
    focus: "文本回复 + 结构化卡片 + 依据感",
    filename: "R6-ai-today-analysis.mp4",
    priority: "first"
  },
  {
    id: "R7",
    title: "AI 下一餐推荐",
    route: "发现页 -> 输入“晚餐吃什么适合减脂”",
    duration: "20-30s",
    focus: "推荐卡片、推荐理由、目标适配",
    filename: "R7-ai-meal-recommendation.mp4",
    priority: "second"
  },
  {
    id: "R8",
    title: "AI 饮水工具",
    route: "发现页 -> 输入“帮我记 300ml 水”",
    duration: "15-25s",
    focus: "ToolHub 动作型能力，饮水卡片或写入反馈",
    filename: "R8-ai-water-tool.mp4",
    priority: "second"
  },
  {
    id: "R9",
    title: "宠物商城",
    route: "商城 -> 进化实验室 -> 装扮空间 -> 积分商城",
    duration: "20-30s",
    focus: "宠物成长、积分、兑换感",
    filename: "R9-mall-growth.mp4",
    priority: "first"
  },
  {
    id: "R10",
    title: "我的页复盘",
    route: "我的 -> 健康档案 -> 周进度 -> 成就区域",
    duration: "15-20s",
    focus: "长期数据、BMI、完成度和成就",
    filename: "R10-profile-review.mp4",
    priority: "second"
  }
];

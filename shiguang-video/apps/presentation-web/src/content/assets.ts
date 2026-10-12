export type AssetStatus = "ready" | "needed" | "optional";

export type MediaAsset = {
  id: string;
  title: string;
  path: string;
  type: "image" | "video" | "audio";
  status: AssetStatus;
  usage: string;
  spec: string;
  priority: "must" | "recommended" | "optional";
};

export const screenshots: MediaAsset[] = [
  {
    id: "S1",
    title: "消息页气泡提示",
    path: "/assets/screenshots/S1-message-hint.png",
    type: "image",
    status: "needed",
    usage: "开场展示原生入口",
    spec: "竖屏 PNG，包含气泡提示局部",
    priority: "must"
  },
  {
    id: "S2",
    title: "小陈记忆卡片堆叠",
    path: "/assets/screenshots/S2-memory-stack.png",
    type: "image",
    status: "needed",
    usage: "聊天识别段展示",
    spec: "竖屏 PNG，记忆卡片堆叠效果",
    priority: "must"
  },
  {
    id: "S3",
    title: "小陈人物卡全屏",
    path: "/assets/screenshots/S3-person-card-chen.png",
    type: "image",
    status: "needed",
    usage: "人物卡段展示",
    spec: "竖屏 PNG",
    priority: "must"
  },
  {
    id: "S4",
    title: "动态拆分后的卡片",
    path: "/assets/screenshots/S4-dynamic-split.png",
    type: "image",
    status: "needed",
    usage: "动态识别段展示",
    spec: "多卡片拆分效果",
    priority: "must"
  },
  {
    id: "S5",
    title: "星图首页全局视图",
    path: "/assets/screenshots/S5-starmap-global.png",
    type: "image",
    status: "needed",
    usage: "星图首页段展示",
    spec: "沉浸式宇宙视觉",
    priority: "must"
  },
  {
    id: "S6",
    title: "AIGC 主题详情页",
    path: "/assets/screenshots/S6-topic-aigc.png",
    type: "image",
    status: "needed",
    usage: "主题聚合段展示",
    spec: "聚合相关人物和记忆",
    priority: "must"
  },
  {
    id: "S7",
    title: "张老师建议卡",
    path: "/assets/screenshots/S7-teacher-zhang.png",
    type: "image",
    status: "needed",
    usage: "补充场景闪烁展示",
    spec: "文案严谨正式",
    priority: "must"
  },
  {
    id: "S8",
    title: "阿杰建议卡",
    path: "/assets/screenshots/S8-ajie-reconnect.png",
    type: "image",
    status: "needed",
    usage: "补充场景闪烁展示",
    spec: "文案温暖破冰",
    priority: "must"
  }
];

export const recordings: MediaAsset[] = [
  {
    id: "R1",
    title: "消息/联系人入口录屏",
    path: "/assets/audio/opening.mp4",
    type: "video",
    status: "ready",
    usage: "开场展示",
    spec: "10s 录屏",
    priority: "must"
  },
  {
    id: "R2",
    title: "聊天识别与建议录屏",
    path: "/assets/audio/chat.mp4",
    type: "video",
    status: "ready",
    usage: "聊天段展示",
    spec: "35s 录屏",
    priority: "must"
  },
  {
    id: "R3",
    title: "人物卡交互录屏",
    path: "/assets/audio/person.mp4",
    type: "video",
    status: "ready",
    usage: "人物卡段展示",
    spec: "25s 录屏",
    priority: "must"
  },
  {
    id: "R4",
    title: "动态拆分录屏",
    path: "/assets/audio/dynamic.mp4",
    type: "video",
    status: "ready",
    usage: "动态段展示",
    spec: "25s 录屏",
    priority: "must"
  },
  {
    id: "R5",
    title: "星图首页录屏",
    path: "/assets/audio/starmap.mp4",
    type: "video",
    status: "ready",
    usage: "星图段展示",
    spec: "25s 录屏",
    priority: "must"
  },
  {
    id: "R6",
    title: "主题详情录屏",
    path: "/assets/app-recordings/R6-topic-detail.mp4",
    type: "video",
    status: "needed",
    usage: "主题段展示",
    spec: "25s 录屏",
    priority: "must"
  },
  {
    id: "R7",
    title: "建议页录屏",
    path: "/assets/audio/suggestions.mp4",
    type: "video",
    status: "ready",
    usage: "建议段展示",
    spec: "25s 录屏",
    priority: "must"
  },
  {
    id: "R8",
    title: "补充场景闪烁录屏",
    path: "/assets/audio/supplementary.mp4",
    type: "video",
    status: "ready",
    usage: "补充场景展示",
    spec: "10s 快速切镜",
    priority: "must"
  }
];

export const uiAssets: MediaAsset[] = [
  {
    id: "U-logo",
    title: "织友 Logo",
    path: "/assets/ui/logo.png",
    type: "image",
    status: "needed",
    usage: "全局品牌展示",
    spec: "透明 PNG",
    priority: "must"
  }
];

export const allAssets = [...screenshots, ...recordings, ...uiAssets];

export function getAsset(id?: string) {
  return allAssets.find((asset) => asset.id === id);
}

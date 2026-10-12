export type StageSection = {
  id:
    | "opening"
    | "chat-interaction"
    | "person-card"
    | "dynamic-perception"
    | "starmap-deep"
    | "suggestions-action"
    | "supplementary-scenes"
    | "closing";
  time: string;
  title: string;
  subtitle: string;
  scene: "opening" | "chat" | "person" | "dynamic" | "starmap" | "suggestions" | "supplementary" | "closing";
  proofAsset?: string;
  fallbackAsset?: string;
  accentAsset?: string;
  callouts: string[];
  action: string;
  feedback: string;
  judgeFocus: string;
  steps: Array<{
    label: string;
    title: string;
    body: string;
  }>;
  voiceover: string;
  audio?: string;
};

export const sections: StageSection[] = [
  {
    id: "opening",
    time: "0:00 - 0:10",
    title: "QQ 织友 Agent",
    subtitle: "原生嵌入的朋友关系陪伴系统",
    scene: "opening",
    proofAsset: "R1",
    accentAsset: "U-logo",
    callouts: ["原生嵌入", "自适应引导", "智能旁白", "关系星图"],
    action: "展示消息页气泡及联系人入口",
    feedback: "在不打扰的前提下提供价值入口",
    judgeFocus: "强调原生感：它不是外挂，而是 QQ 的智能底座",
    steps: [
      {label: "01", title: "原生集成", body: "嵌入消息页与联系人页，不抢导航。"},
      {label: "02", title: "主动感知", body: "只有发现高价值信号时才轻提醒。"},
      {label: "03", title: "情感导向", body: "一切以“关系温度”和“自然关心”为核心。"}
    ],
    voiceover:
      "织友原生嵌入在 QQ 场景中，不抢主导航。联系人页是它的常驻入口，而消息页只在感知到高价值信号时，才会轻轻提醒。",
    audio: "/assets/audio/opening.mp4"
  },
  {
    id: "chat-interaction",
    time: "0:10 - 0:45",
    title: "聊天侧智能感知",
    subtitle: "记一下 + AI 建议，双链路辅助社交",
    scene: "chat",
    proofAsset: "R2",
    fallbackAsset: "S2",
    accentAsset: "U-logo",
    callouts: ["多信号识别", "记忆卡片", "分寸话术", "一键微调"],
    action: "点击“记一下”并呼出“织友”建议",
    feedback: "展示记忆拆分确认与回复草稿生成",
    judgeFocus: "记录与建议分离，尊重用户的社交控制权",
    steps: [
      {label: "识别", title: "多维感知", body: "从一句话中拆解生日、赛事等多个信号。"},
      {label: "控制", title: "人工确认", body: "记忆必须经用户点击确认后方可织入。"},
      {label: "辅助", title: "策略输出", body: "提供不同分寸的回复选项，减少社交压力。"}
    ],
    voiceover:
      "织友不会静默保存聊天，而是敏锐识别信号并拆成待确认的记忆卡。记录和建议路径是分开的：“记一下”负责关系沉淀，“织友”则根据上下文生成更有分寸的回复草稿。",
    audio: "/assets/audio/chat.mp4"
  },
  {
    id: "person-card",
    time: "0:45 - 1:10",
    title: "人物记忆卡",
    subtitle: "记忆回流，构建下一次开口的自然依据",
    scene: "person",
    proofAsset: "R3",
    fallbackAsset: "S3",
    accentAsset: "U-logo",
    callouts: ["关系温度", "相处建议", "记忆回流", "标签化管理"],
    action: "从聊天点头像进入人物卡",
    feedback: "展示记忆如何变成标签和相处建议",
    judgeFocus: "人物卡是动态的关系看板，而非静态的通讯录",
    steps: [
      {label: "温度", title: "直观状态", body: "热度反映最近互动深度与照看频率。"},
      {label: "依据", title: "相处建议", body: "基于历史记忆提供自然的开场白。"},
      {label: "闭环", title: "回流星图", body: "支持快速跳转回星图查看关系全景。"}
    ],
    voiceover:
      "刚才确认的信息已经回流到了小陈的人物卡。它不是死板的资料页，而是把零散记忆整理成了具体的相处建议 and 下一次开口的自然依据。",
    audio: "/assets/audio/person.mp4"
  },
  {
    id: "dynamic-perception",
    time: "1:10 - 1:35",
    title: "动态空间感知",
    subtitle: "从动态中拾取关系碎片的深度识别",
    scene: "dynamic",
    proofAsset: "R4",
    fallbackAsset: "S4",
    accentAsset: "U-logo",
    callouts: ["长文拆解", "多点记录", "低压力织入"],
    action: "在小沐动态下点“记一下”",
    feedback: "展示单条动态拆解出多张记忆卡",
    judgeFocus: "空间动态是感知朋友近况的第一现场",
    steps: [
      {label: "解析", title: "多点触达", body: "一条长动态可同时识别出计划、喜好等碎片。"},
      {label: "筛选", title: "精准织入", body: "用户可自由选择要保留哪几部分记忆。"},
      {label: "无声", title: "轻量动作", body: "不干扰社交原流程，仅在背后默默守护。"}
    ],
    voiceover:
      "动态也是重要的信号源。织友能从一条复杂的动态中拆解出多条有价值的线索。用户掌握最终确认权，让每一份关心都有据可循。",
    audio: "/assets/audio/dynamic.mp4"
  },
  {
    id: "starmap-deep",
    time: "1:35 - 2:15",
    title: "深度星图：关系与主题聚合",
    subtitle: "打破时空碎片，重组完整叙事",
    scene: "starmap",
    proofAsset: "R5",
    fallbackAsset: "S5",
    accentAsset: "U-logo",
    callouts: ["沉浸视觉", "跨场景聚合", "相关人物", "主题建议"],
    action: "展示星图全景并切入主题详情",
    feedback: "展示发光节点与 AIGC 比赛主题深度聚合",
    judgeFocus: "星图是对混乱聊天记忆的秩序化重组",
    steps: [
      {label: "视觉", title: "发光宇宙", body: "用亮度反映关系热度，用连线反映主题关联。"},
      {label: "跨界", title: "时空打破", body: "自动聚合聊天记录与动态记忆。"},
      {label: "人脉", title: "关系映射", body: "列出所有参与此主题的朋友节点。"}
    ],
    voiceover:
      "保存后的线索沉淀为星图。它不仅能直观呈现关系星空，更能按主题进行深度聚合。比如 AIGC 比赛，织友打破了聊天和动态的边界，把所有相关的人、事、待办聚合在一起，让复杂的社交脉络一目了然。",
    audio: "/assets/audio/starmap.mp4"
  },
  {
    id: "suggestions-action",
    time: "2:15 - 2:45",
    title: "行动建议中心",
    subtitle: "从静态记忆到动态关心的最后一公里",
    scene: "suggestions",
    proofAsset: "R7",
    fallbackAsset: "S6",
    accentAsset: "U-logo",
    callouts: ["优先处理", "可以先联系", "轻量祝福"],
    action: "浏览建议页并点击生成操作",
    feedback: "展示不同力度的行动卡片与一键生成能力",
    judgeFocus: "不仅告诉你该记什么，更告诉你该做什么",
    steps: [
      {label: "分级", title: "优先级管理", body: "按紧急度排列需要照看的事项。"},
      {label: "温度", title: "破冰推荐", body: "提醒照看久未互动的“冷却中”朋友。"},
      {label: "自然", title: "无压行动", body: "推荐低门槛的祝福或询问，保持自然感。"}
    ],
    voiceover:
      "建议页将星图中的静态记忆转化为动态行动：无论是处理迫在眉睫的截止日期，还是通过轻量祝福照看那些久未联系的朋友，织友总能基于星图数据，给出最合适的“下一步”。",
    audio: "/assets/audio/suggestions.mp4"
  },
  {
    id: "supplementary-scenes",
    time: "2:45 - 3:00",
    title: "多元场景分寸感",
    subtitle: "懂严谨、也懂破冰，照看每一份独特性",
    scene: "supplementary",
    proofAsset: "R8",
    fallbackAsset: "S7",
    accentAsset: "U-logo",
    callouts: ["正式场景", "久未联系", "情绪安抚"],
    action: "快速切换张老师与阿杰的卡片",
    feedback: "展示文案在不同关系下的自适应调整",
    judgeFocus: "分寸感是社交 Agent 的核心竞争力",
    steps: [
      {label: "张老师", title: "正式得体", body: "面对长辈或老师，建议文案严谨有礼。"},
      {label: "阿杰", title: "温暖破冰", body: "面对老友，建议文案轻松随性。"},
      {label: "小雨", title: "情绪照看", body: "面对低能量状态，建议克制关怀。"}
    ],
    voiceover:
      "面对老师的正式、面对阿杰的久违，织友会根据场景调整分寸。它不自动发送，只作为你的智能旁白，助你更自然地照看每一段关系。",
    audio: "/assets/audio/supplementary.mp4"
  },
  {
    id: "closing",
    time: "3:00 - 3:10",
    title: "让每一份记忆，都有温度",
    subtitle: "QQ 织友：你的社交智能合伙人",
    scene: "closing",
    proofAsset: "R1",
    accentAsset: "U-logo",
    callouts: ["长效陪伴", "自然连接", "智能守护"],
    action: "展示最终 Logo 与标语",
    feedback: "品牌心智植入",
    judgeFocus: "总结核心价值：温度与陪伴",
    steps: [
      {label: "初衷", title: "不忘初心", body: "回归社交本源，让关心变得简单。"},
      {label: "愿景", title: "温暖连接", body: "用技术消解社交隔阂。"}
    ],
    voiceover:
      "QQ 织友，让每一份记忆，都成为关系的温度。"
  }
];

# QQ 织友 Agent 视频演示系统说明

## 启动

```bash
cd shiguang-video
npm install
npm run sync:assets
npm run dev
```

浏览器打开：

```text
http://localhost:3100
```

网页舞台使用左右方向键切换段落，适合 OBS 录制 1920×1080 横屏画面。

## 素材放置

主素材库位于：

```text
shiguang-video/public/assets/
```

Next.js 预览需要把素材同步到：

```text
shiguang-video/apps/presentation-web/public/assets/
```

每次新增或替换素材后，运行：

```bash
npm run sync:assets
```

## 常用命令

```bash
npm run build
npm run remotion:render:ai
npm run remotion:render:loop
```

Remotion 渲染结果会输出到 `public/assets/remotion-renders/`，渲染后同样建议执行 `npm run sync:assets`。


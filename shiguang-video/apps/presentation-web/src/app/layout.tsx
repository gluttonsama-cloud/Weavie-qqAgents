import type {Metadata} from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "食光管家视频演示舞台",
  description: "用于录制食光管家 7 分钟答辩演示视频的高级网页舞台"
};

export default function RootLayout({children}: {children: React.ReactNode}) {
  return (
    <html lang="zh-CN">
      <body>{children}</body>
    </html>
  );
}

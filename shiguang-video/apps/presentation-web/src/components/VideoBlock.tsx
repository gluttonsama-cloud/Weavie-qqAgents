import {MediaAsset} from "@/content/assets";

export function VideoBlock({asset}: {asset?: MediaAsset}) {
  if (!asset || asset.status !== "ready") {
    return (
      <div className="flex aspect-video w-full flex-col justify-between rounded-[28px] border border-[#d8decf] bg-[#fffdf6]/78 p-8 shadow-[0_24px_70px_rgba(48,61,47,0.12)]">
        <div>
          <div className="text-sm font-semibold uppercase tracking-[0.2em] text-[#3f6546]">
            待替换视频 {asset?.id ?? "VIDEO"}
          </div>
          <h3 className="mt-4 text-4xl font-semibold text-[#263028]">{asset?.title ?? "等待录屏素材"}</h3>
          <p className="mt-5 max-w-[560px] text-lg leading-8 text-[#687168]">
            {asset?.spec ?? "把对应 MP4 放入 public/assets 后，在 assets.ts 中标记 ready。"}
          </p>
        </div>
        <div className="rounded-2xl bg-[#f3efe5] px-5 py-4 text-sm text-[#687168]">
          缺素材时会显示这张需求卡，方便按照清单补齐。
        </div>
      </div>
    );
  }

  return (
    <video
      className="aspect-video w-full rounded-[28px] object-cover shadow-[0_24px_70px_rgba(48,61,47,0.12)]"
      src={asset.path}
      autoPlay
      loop
      playsInline
      controls
    />
  );
}

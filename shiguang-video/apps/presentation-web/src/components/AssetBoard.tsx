import {allAssets} from "@/content/assets";
import {recordingChecklist} from "@/content/recordingChecklist";

export function AssetBoard() {
  return (
    <div className="grid grid-cols-[1fr_1.05fr] gap-8">
      <div className="rounded-[32px] border border-white/70 bg-white/55 p-6 shadow-glass backdrop-blur-2xl">
        <h3 className="text-2xl font-semibold text-ink">素材状态</h3>
        <div className="mt-5 space-y-3">
          {allAssets.slice(0, 12).map((asset) => (
            <div key={asset.id} className="flex items-center justify-between rounded-2xl bg-white/60 px-4 py-3">
              <div>
                <div className="text-sm font-semibold text-ink">
                  {asset.id} {asset.title}
                </div>
                <div className="mt-1 text-xs text-muted">{asset.usage}</div>
              </div>
              <span
                className={`rounded-full px-3 py-1 text-xs font-semibold ${
                  asset.status === "ready" ? "bg-sage-100 text-sage-700" : "bg-[#f0e4cf] text-[#8a6a2f]"
                }`}
              >
                {asset.status === "ready" ? "已占位" : "待补"}
              </span>
            </div>
          ))}
        </div>
      </div>
      <div className="rounded-[32px] border border-white/70 bg-white/55 p-6 shadow-glass backdrop-blur-2xl">
        <h3 className="text-2xl font-semibold text-ink">第一批录屏</h3>
        <div className="mt-5 space-y-3">
          {recordingChecklist
            .filter((item) => item.priority === "first")
            .map((item) => (
              <div key={item.id} className="rounded-2xl bg-white/60 p-4">
                <div className="flex items-center justify-between">
                  <div className="text-sm font-semibold text-ink">
                    {item.id} {item.title}
                  </div>
                  <div className="text-xs text-sage-700">{item.duration}</div>
                </div>
                <div className="mt-2 text-xs leading-5 text-muted">{item.route}</div>
                <div className="mt-2 text-xs font-medium text-sage-700">{item.filename}</div>
              </div>
            ))}
        </div>
      </div>
    </div>
  );
}

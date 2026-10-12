import {MediaAsset} from "@/content/assets";
import {VideoBlock} from "@/components/VideoBlock";

export function RemotionBlock({asset}: {asset?: MediaAsset}) {
  return <VideoBlock asset={asset} />;
}

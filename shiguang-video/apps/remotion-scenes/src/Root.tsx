import {Composition} from "remotion";
import {AIPipeline} from "./scenes/AIPipeline";
import {HealthLoop} from "./scenes/HealthLoop";

export function Root() {
  return (
    <>
      <Composition
        component={AIPipeline}
        durationInFrames={210}
        fps={30}
        height={1080}
        id="AIPipeline"
        width={1920}
      />
      <Composition
        component={HealthLoop}
        durationInFrames={180}
        fps={30}
        height={1080}
        id="HealthLoop"
        width={1920}
      />
    </>
  );
}

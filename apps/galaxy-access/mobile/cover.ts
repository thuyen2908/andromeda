import { execa } from "execa";

import type { Area, Cover } from "./phone.ts";

/** The clock of the test and the video are not exactly the same, and a key stays grey for a moment. */
const margin = 2000;

/** Black boxes for ffmpeg, as parts of the width and the height, because the video is smaller than the screen. */
export function boxes(covers: Cover[], screen: { width: number; height: number }, start?: number): string {
  const second = (time: number) => Math.max(0, (time - (start ?? 0)) / 1000).toFixed(1);
  return covers
    .map(({ area, from, to }) => {
      const box = [
        `x=iw*${(area.left / screen.width).toFixed(4)}`,
        `y=ih*${(area.top / screen.height).toFixed(4)}`,
        `w=iw*${((area.right - area.left) / screen.width).toFixed(4)}`,
        `h=ih*${((area.bottom - area.top) / screen.height).toFixed(4)}`,
        "color=black",
        "t=fill",
      ];
      // A picture has no time.
      if (start !== undefined) {
        const end = to === undefined ? "" : `*lte(t,${second(to + margin)})`;
        box.push(`enable='gte(t,${second(from - margin)})${end}'`);
      }
      return `drawbox=${box.join(":")}`;
    })
    .join(",");
}

/**
 * Draws the boxes into a video file, or into a picture that is only in memory.
 * It fails when that is not possible, so nothing uncovered gets out.
 */
export async function drawBoxes(from: string | Uint8Array, to: string, filter: string): Promise<void> {
  const video = ["-c:v", "libx264", "-preset", "veryfast", "-crf", "28", "-pix_fmt", "yuv420p", "-an"];
  const isVideo = to.endsWith(".mp4");
  const options = isVideo ? video : ["-frames:v", "1"];
  // Android records a new picture only when something moves, so a video can end while a box is still there.
  // The last picture stays a little longer, and then a person sees it without the box.
  const longer = `fps=15,tpad=stop_mode=clone:stop_duration=${(2 * margin) / 1000},`;
  const input = typeof from === "string" ? from : "pipe:0";
  await execa(
    "ffmpeg",
    ["-loglevel", "error", "-y", "-i", input, "-vf", (isVideo ? longer : "") + filter, ...options, to],
    typeof from === "string" ? {} : { input: from },
  );
}

/** The smallest area that holds all of them. */
export const around = (areas: Area[], extra = 0): Area => ({
  left: Math.min(...areas.map(({ left }) => left)) - extra,
  top: Math.min(...areas.map(({ top }) => top)) - extra,
  right: Math.max(...areas.map(({ right }) => right)) + extra,
  bottom: Math.max(...areas.map(({ bottom }) => bottom)) + extra,
});

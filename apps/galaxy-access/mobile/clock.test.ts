import { afterEach, describe, expect, it, vi } from "vitest";

import { isInQueue, verifyQueue } from "./clock.ts";
import { adb } from "./emulator.ts";
import type { Element } from "./phone.ts";

vi.mock("./emulator.ts", () => ({ adb: vi.fn<typeof adb>().mockResolvedValue("") }));

type Screen = () => Promise<Element[]>;

const element = (text: string, top: number): Element => ({
  text,
  top,
  bottom: top + 20,
  left: 0,
  right: 20,
  kind: "",
  clickable: false,
});

const queue = (...cards: Element[]): Element[] => [element("NAILS", 0), element("HAIR", 0), ...cards];

afterEach(() => {
  vi.clearAllMocks();
  vi.restoreAllMocks();
});

describe("Android home queue scans", () => {
  it("stops on a position that repeats after a different position", async () => {
    const top = queue(element("#1 Someone else", 30));
    const other = queue(element("#2 Another employee", 35));
    const screen = vi
      .fn<Screen>()
      .mockResolvedValueOnce(top)
      .mockResolvedValueOnce(other)
      .mockResolvedValue(top);

    await expect(isInQueue({ device: "test", screen }, "Employee")).resolves.toBe(false);
    expect(adb).toHaveBeenCalledTimes(2);
  });

  it("does not swipe after the scan deadline", async () => {
    const now = vi.spyOn(Date, "now").mockReturnValueOnce(0).mockReturnValue(12_000);
    const screen = vi.fn<Screen>().mockResolvedValue(queue(element("#1 Someone else", 30)));

    await expect(isInQueue({ device: "test", screen }, "Employee")).rejects.toThrow(
      "Timed out inspecting the home queue.",
    );
    expect(now).toHaveBeenCalled();
    expect(adb).not.toHaveBeenCalled();
  });

  it("can verify absence in an empty queue", async () => {
    const screen = vi.fn<Screen>().mockResolvedValue(queue());
    await expect(verifyQueue({ device: "test", screen }, "Employee", false)).resolves.toBeUndefined();
  });

  it("retries a transient screen inspection error", async () => {
    const screen = vi
      .fn<Screen>()
      .mockRejectedValueOnce(new Error("Screen unavailable"))
      .mockResolvedValue(queue(element("#1 Employee", 30)));

    await expect(verifyQueue({ device: "test", screen }, "Employee", true)).resolves.toBeUndefined();
    expect(screen).toHaveBeenCalledTimes(2);
  });

  it("rethrows a screen inspection error at the verification deadline", async () => {
    vi.spyOn(Date, "now").mockReturnValueOnce(0).mockReturnValue(12_000);
    const error = new Error("Screen unavailable");
    const screen = vi.fn<Screen>().mockRejectedValue(error);

    await expect(verifyQueue({ device: "test", screen }, "Employee", true)).rejects.toBe(error);
  });
});

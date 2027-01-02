import { join } from "node:path";
import { createInterface } from "node:readline";
import { setTimeout as wait } from "node:timers/promises";

import { execa } from "execa";

import { adb, killDescendants } from "./emulator.ts";

const app = "app.xsofts.pos.staging";

interface Answer {
  id?: number;
  error?: { message: string };
  result?: { isError?: boolean; content?: { text?: string }[] };
}

/** The screen as Maestro sends it, with short names to save space. */
interface Node {
  b?: string;
  txt?: string;
  a11y?: string;
  cls?: string;
  clickable?: boolean;
  c?: Node[];
}

export interface Area {
  left: number;
  top: number;
  right: number;
  bottom: number;
}

export interface Element extends Area {
  text: string;
  kind: string;
  clickable: boolean;
}

/** A part of the screen that the video and the pictures do not show. The times are milliseconds, like `Date.now()`. */
export interface Cover {
  area: Area;
  from: number;
  /** Missing as long as it is still covered. */
  to?: number;
}

/** A wait for something on the screen. Without a time of its own, it is the 17 seconds of Maestro. */
interface Wait {
  visible?: string;
  notVisible?: string;
  timeout: number;
}
interface Action {
  extendedWaitUntil?: Wait;
  assertVisible?: string;
  assertNotVisible?: string;
  [other: string]: unknown;
}
export type Command = Action | "hideKeyboard";

function waitOf(command: Command): Wait | undefined {
  if (typeof command === "string") return undefined;
  const { extendedWaitUntil, assertVisible, assertNotVisible } = command;
  if (assertVisible !== undefined) return { visible: assertVisible, timeout: 17_000 };
  if (assertNotVisible !== undefined) return { notVisible: assertNotVisible, timeout: 17_000 };
  return extendedWaitUntil;
}

/** Shorter than the 4 seconds that the app shows a message. */
const slice = 2500;

/** More than any command needs, apart from the time that it says itself. Maestro would wait 2 minutes, longer than a case may take. */
const spare = 30_000;

/** How long Maestro may take for these commands, in milliseconds. */
export function limitOf(commands: object): number {
  const own = JSON.stringify(commands).matchAll(/"timeout":(\d+)/g);
  return [...own].reduce((sum, [, time]) => sum + Number(time), spare);
}

/**
 * Our hands on the phone. One Maestro keeps running for all steps, because starting it takes seconds each time.
 * `maestro mcp` is made for AI agents, so only this file knows how to talk to it.
 */
export class Phone {
  readonly device: string;
  /** Called before every tap, so that the video can show its place. */
  onTap: (x: number, y: number) => Promise<void> = async () => {};
  /** Called for every message that the app shows at the top, such as "Technician not found". It can be the same one again. */
  onMessage: (text: string) => void = () => {};
  covers: Cover[] = [];
  readonly #maestro;
  readonly #waiting = new Map<number, (answer: Answer) => void>();
  #lastId = 0;
  #weStoppedIt = false;

  constructor(device: string) {
    this.device = device;
    // Its viewer would show the screen on a web page, and two of them on one computer want the same port.
    this.#maestro = execa("maestro", ["mcp", "--no-viewer"], {
      buffer: false,
      env: { MAESTRO_CLI_NO_ANALYTICS: "1" },
      killDescendants,
      reject: false,
      stderr: "ignore",
    });
    createInterface({ input: this.#maestro.stdout }).on("line", (line) => {
      if (!line.startsWith("{")) return; // It also prints notes for people.
      // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the protocol says so, and a missing field is handled
      const answer = JSON.parse(line) as Answer;
      if (answer.id !== undefined) this.#waiting.get(answer.id)?.(answer);
    });
  }

  async connect(): Promise<void> {
    const client = { name: "andromeda", version: "1" };
    const params = { protocolVersion: "2025-06-18", capabilities: {}, clientInfo: client };
    await this.#ask("initialize", params, "the start", spare);
    this.#send({ method: "notifications/initialized" });
  }

  /** Runs commands of Maestro, such as `{ tapOn: "OK" }`. See https://docs.maestro.dev/reference/commands-available */
  async run(...commands: Command[]): Promise<void> {
    for (const command of commands) {
      const awaited = waitOf(command);
      // oxlint-disable-next-line no-await-in-loop -- one after the other, as in a file of Maestro
      await (awaited ? this.#wait(awaited) : this.#run(command));
    }
  }

  /**
   * Waits in slices, and looks at the screen in between, because a message of the app is gone long before a wait is over.
   * So a wait that ends quickly costs nothing more.
   */
  async #wait({ timeout, ...what }: Wait): Promise<void> {
    const end = Date.now() + timeout;
    while (true) {
      const left = Math.max(end - Date.now(), 1);
      // oxlint-disable no-await-in-loop -- each slice follows the one before
      try {
        await this.#run({ extendedWaitUntil: { ...what, timeout: Math.min(left, slice) } });
        return;
      } catch (error) {
        // Something else than a missing text, such as no answer.
        if (!String(error).includes("Assertion is false")) throw error;
        // Before the look, because that takes time, and the text may have come meanwhile.
        const isOver = Date.now() >= end;
        await this.#look().catch(() => {});
        if (isOver) throw error;
      }
      // oxlint-enable no-await-in-loop
    }
  }

  async #run(...commands: Command[]): Promise<void> {
    // JSON is also YAML, so nothing has to be escaped.
    const yaml = `appId: ${app}\n---\n${JSON.stringify(commands)}`;
    // Only the kinds of the commands, because the place of a tap can give a PIN away.
    const kinds = commands
      .flatMap((command) => (typeof command === "string" ? command : Object.keys(command)))
      .join(", ");
    await this.#tool("run", { yaml }, kinds, limitOf(commands));
  }

  async runFile(name: string, limit: number): Promise<void> {
    await this.#tool("run", { files: [join(import.meta.dirname, name)] }, name, limit);
  }

  /** Waits for the text, and taps in its middle. */
  async tapText(text: string): Promise<void> {
    await this.run({ extendedWaitUntil: { visible: text, timeout: 30_000 } });
    await this.tap(...middle(find(await this.screen(), text)));
  }

  async tap(x: number, y: number): Promise<void> {
    await this.onTap(x, y);
    await tapAt(this.device, x, y);
  }

  /**
   * Hides a secret in the video and in the picture at the end, because everyone can see them.
   * `from` can be in the past. Call what it returns when the secret is gone from the screen.
   */
  cover(area: Area, from = Date.now()): () => void {
    const cover: Cover = { area, from };
    this.covers.push(cover);
    return () => {
      cover.to = Date.now();
    };
  }

  /**
   * Everything on the screen, for what has no text of its own and is found by its place.
   * Waits until nothing moves, because a tap on something that still moves can miss it.
   */
  async screen(): Promise<Element[]> {
    const places = (elements: Element[]) =>
      elements.map(({ left, top, right, bottom }) => `${left} ${top} ${right} ${bottom}`).join();
    let elements = await this.#look();
    // Some things never stop, such as a wheel that turns.
    const end = Date.now() + 3000;
    while (Date.now() < end) {
      const before = places(elements);
      // oxlint-disable no-await-in-loop -- looks again until it stands still
      await wait(100);
      elements = await this.#look();
      // oxlint-enable no-await-in-loop
      if (places(elements) === before) break;
    }
    return elements;
  }

  async #look(): Promise<Element[]> {
    // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the format of the pinned Maestro version
    const { elements } = JSON.parse(
      await this.#tool("inspect_screen", {}, "a look at the screen", spare),
    ) as { elements: Node[] };
    for (const text of messagesIn(elements)) this.onMessage(text);
    return elements.flatMap(flatten);
  }

  async stop(): Promise<void> {
    this.#weStoppedIt = true;
    this.#maestro.kill();
    await this.#maestro;
  }

  async #tool(name: string, options: object, what: string, limit: number): Promise<string> {
    const params = { name, arguments: { device_id: this.device, ...options } };
    const { error, result } = await this.#ask("tools/call", params, what, limit);
    const texts = result?.content?.map(({ text }) => text ?? "") ?? [];
    if (error ?? result?.isError) throw new Error(error?.message ?? texts.join("\n"));
    return texts.at(-1) ?? "";
  }

  /** `what` is for the message when no answer comes. Everyone can read it. */
  async #ask(method: string, params: object, what: string, limit: number): Promise<Answer> {
    const id = ++this.#lastId;
    let timer: NodeJS.Timeout | undefined;
    const answer = new Promise<Answer>((resolve, reject) => {
      this.#waiting.set(id, resolve);
      timer = setTimeout(
        () =>
          reject(
            new Error(
              `Maestro gave no answer to "${what}" within ${limit / 1000} seconds. Look at the video to see if the app was fine, then run the case again.`,
            ),
          ),
        limit,
      );
    });
    this.#send({ id, method, params });
    const stopped = this.#maestro.then(() => {
      throw new Error(
        this.#weStoppedIt
          ? `We stopped Maestro before it answered to "${what}".`
          : "Maestro has stopped. Try `maestro mcp` in a terminal to see why.",
      );
    });
    try {
      return await Promise.race([answer, stopped]);
    } finally {
      clearTimeout(timer);
      this.#waiting.delete(id);
    }
  }

  #send(message: object): void {
    this.#maestro.stdin.write(`${JSON.stringify({ jsonrpc: "2.0", ...message })}\n`);
  }
}

/**
 * With `adb`, because a tap of Maestro waits for the animations of all windows, up to 5 seconds before and 5 after it.
 * Sometimes the one of Android's status bar never ends. Then each tap took 10 seconds, see docs/decisions/one-spec-for-all-platforms.md
 */
export async function tapAt(device: string, x: number, y: number): Promise<void> {
  await adb("-s", device, "shell", "input", "tap", `${Math.round(x)}`, `${Math.round(y)}`);
}

export function find(screen: Element[], text: string): Element {
  const element = screen.find((candidate) => candidate.text === text);
  if (!element) throw new Error(`"${text}" is not on the screen.`);
  return element;
}

export const middle = ({ left, top, right, bottom }: Element): [number, number] => [
  (left + right) / 2,
  (top + bottom) / 2,
];

/** The app shows a message in a box that touches the top of the screen in the middle, and a tap closes it. */
export function messagesIn(nodes: Node[]): string[] {
  const all = nodes.flatMap(flatten);
  const width = Math.max(...all.map(({ right }) => right));
  const height = Math.max(...all.map(({ bottom }) => bottom));
  // The menu also touches the top, but it is as high as the screen.
  const isMessage = ({ clickable, left, top, right, bottom }: Element) =>
    clickable && top === 0 && left > 0 && Math.abs(left + right - width) < width / 10 && bottom < height / 3;
  const look = (node: Node): string[] => {
    const inside = flatten(node);
    const text = inside.flatMap((one) => one.text || []).join(" ");
    return text && inside.slice(0, 1).some(isMessage) ? [text] : (node.c ?? []).flatMap(look);
  };
  return nodes.flatMap(look);
}

export function flatten(node: Node): Element[] {
  const [left = 0, top = 0, right = 0, bottom = 0] = (node.b?.match(/-?\d+/g) ?? []).map(Number);
  const element = {
    text: node.txt || node.a11y || "",
    kind: node.cls ?? "",
    clickable: node.clickable ?? false,
    left,
    top,
    right,
    bottom,
  };
  return [element, ...(node.c ?? []).flatMap(flatten)];
}

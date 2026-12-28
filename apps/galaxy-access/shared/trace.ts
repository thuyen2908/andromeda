import { strFromU8, strToU8, unzipSync, zipSync } from "fflate";

const hidden = "<hidden>";

/** Fields that hold a secret, whatever the app calls them exactly, such as `portalPassword` or `accessToken`. */
const secretField = String.raw`[\w-]*(?:password|passcode|token|secret|api_?key|activation_?code)|pin|pin_?code`;
/** In a text of a text, such as the body of a call, each quote has backslashes in front. */
const quote = String.raw`\\*"`;
const value = String.raw`${quote}(?:[^"\\]|\\+[^"\\])*${quote}|-?\d+(?:\.\d+)?`;
/** The answers of Firestore write {"pin":{"stringValue":"1234"}}. */
const fields = new RegExp(
  String.raw`(${quote}(?:${secretField})${quote}\s*:\s*(?:\{\s*${quote}\w+Value${quote}\s*:\s*)?)(?:${value})`,
  "gi",
);
/** Names of headers, and of the parts of an address behind the "?". */
const secretName = /cookie|auth|token|key|secret|session|password|^g?sid$/i;
const sessionKey = /eyJ[\w-]{8,}\.[\w-]{8,}\.[\w-]*/g;
const inAddress = /([?&;](?:[\w-]*(?:token|key|secret|session|auth|password)[\w-]*|g?sid)=)[^&"'\\\s<>]+/gi;

/** `secrets` are the values of our own: addresses, logins and PINs. */
export function cleanTrace(zip: Uint8Array, secrets: string[]): Uint8Array {
  const known = secrets.map((secret) => search(secret));
  const cleaned: Record<string, Uint8Array> = {};
  for (const [name, content] of Object.entries(unzipSync(zip))) {
    if (isLeftOut(name)) continue;
    const text = asText(content);
    cleaned[name] = text === undefined ? content : strToU8(cleanText(name, text, known));
  }
  for (const [name, content] of Object.entries(cleaned)) {
    // One letter for each byte, so that this also looks into files that are no text.
    const letters = strFromU8(content, true);
    if (known.some(({ find }) => letters.search(find) !== -1) || letters.search(sessionKey) !== -1) {
      throw new Error(`A secret is left in ${name}.`);
    }
  }
  return zipSync(cleaned);
}

/**
 * The pictures between the steps, because nobody can search them, and the video shows the same.
 * The attachments, because the report has them already. And the code and the fonts of the app, because they are most of the file.
 */
const isLeftOut = (name: string) =>
  /^(?:screencast|attachments)\/|^resources\/.*\.(?:webm|js|mjs|map|woff2?)$/.test(name);

interface Known {
  find: RegExp;
  instead: string;
}

const escape = (text: string) => text.replaceAll(/[.*+?^${}()|[\]\\/-]/g, String.raw`\$&`);

function search(secret: string): Known {
  if (URL.canParse(secret)) {
    // The app also asks other servers of the same owner, such as the one for its data.
    const domain = new URL(secret).hostname.split(".").slice(-2).join(".");
    return {
      find: new RegExp(String.raw`(?:[a-z0-9-]+\.)*${escape(domain)}`, "gi"),
      instead: "staging.example",
    };
  }
  const forms = [...new Set([secret, encodeURIComponent(secret), JSON.stringify(secret).slice(1, -1)])];
  const any = forms.map((form) => escape(form)).join("|");
  // A PIN is so short that it is also a part of other numbers and names.
  if (secret.length < 8)
    return { find: new RegExp(`(?<![\\w.#-])(?:${any})(?![\\w.-])`, "g"), instead: hidden };
  return { find: new RegExp(any, "gi"), instead: hidden };
}

function asText(content: Uint8Array): string | undefined {
  try {
    return new TextDecoder("utf-8", { fatal: true }).decode(content);
  } catch {
    return undefined;
  }
}

function cleanText(name: string, text: string, known: Known[]): string {
  let clean = text;
  if (name.endsWith(".network")) clean = eachLine(text, cleanCall);
  if (name.endsWith(".trace")) clean = eachLine(text, cleanAction);
  clean = clean
    .replaceAll(
      fields,
      (_all, start: string) => `${start}${start.includes("\\") ? `\\"${hidden}\\"` : `"${hidden}"`}`,
    )
    .replaceAll(sessionKey, hidden)
    .replaceAll(inAddress, `$1${hidden}`);
  for (const { find, instead } of known) clean = clean.replaceAll(find, instead);
  return clean;
}

function eachLine(text: string, change: (event: Event) => Event | undefined): string {
  return text
    .split("\n")
    .flatMap((line) => {
      if (!line) return [line];
      // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the format of the pinned Playwright version
      const event = change(JSON.parse(line) as Event);
      return event ? [JSON.stringify(event)] : [];
    })
    .join("\n");
}

interface Pair {
  name: string;
  value: string;
}
interface Event {
  type: string;
  method?: string;
  title?: string;
  params?: { text?: string };
  snapshot?: Record<"request" | "response", { headers: Pair[]; cookies: Pair[]; queryString?: Pair[] }>;
}

function cleanCall(event: Event): Event {
  for (const side of [event.snapshot?.request, event.snapshot?.response]) {
    if (!side) continue;
    side.cookies = [];
    for (const pair of [...side.headers, ...(side.queryString ?? [])]) {
      if (secretName.test(pair.name)) pair.value = hidden;
    }
  }
  return event;
}

function cleanAction(event: Event): Event | undefined {
  if (event.type === "screencast-frame") return undefined;
  // Tests type a PIN with the keyboard, and it can be the one of any employee.
  if (/keyboard|^type$/i.test(event.method ?? "") || event.title?.startsWith('Type "')) {
    if (event.params?.text !== undefined) event.params.text = hidden;
    if (event.title) event.title = event.title.replace(/".*"/s, `"${hidden}"`);
  }
  return event;
}

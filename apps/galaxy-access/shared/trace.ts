import { strFromU8, strToU8, unzipSync, zipSync } from "fflate";

const hidden = "<hidden>";

/** Fields that hold a secret, whatever the app calls them exactly, such as `portalPassword` or `accessToken`. */
const secretField = String.raw`[\w-]*(?:password|passcode|token|secret|api_?key|activation_?code)|pin|pin_?code`;
/** The answers of Firestore write {"pin":{"stringValue":"1234"}}. In a text of a text, each quote has backslashes in front. */
const field = new RegExp(
  String.raw`(\\*)"(?:${secretField})\1"\s*:\s*(?:\{\s*\\*"\w+Value\\*"\s*:\s*)?`,
  "gi",
);
/** Names of headers, and of the parts of an address behind the "?". */
const secretName = /cookie|auth|token|key|secret|session|password|^g?sid$/i;
/** A picture of the page keeps the text of its fields, also behind the stars. */
const passwordInput = /\{(?:"(?:[^"\\]|\\.)*"|[^{}"])*"type":"password"(?:"(?:[^"\\]|\\.)*"|[^{}"])*\}/gi;
const typedValue = /("(?:__playwright_value_|value)":)"(?:[^"\\]|\\.)*"/gi;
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
  clean = hideFields(clean)
    .replaceAll(passwordInput, (input) => input.replace(typedValue, `$1"${hidden}"`))
    .replaceAll(sessionKey, hidden)
    .replaceAll(inAddress, `$1${hidden}`);
  for (const { find, instead } of known) clean = clean.replaceAll(find, instead);
  return clean;
}

function hideFields(text: string): string {
  let clean = "";
  let from = 0;
  for (const { 0: name, 1: backslashes = "", index } of text.matchAll(field)) {
    const start = index + name.length;
    const end = endOfValue(text, start);
    // The second one is inside a value that is hidden already.
    if (end === undefined || index < from) continue;
    clean += `${text.slice(from, start)}${backslashes}"${hidden}${backslashes}"`;
    from = end;
  }
  return clean + text.slice(from);
}

/** Finds the end of a text or a number. A quote inside a text has more backslashes in front than the one that ends it. */
function endOfValue(text: string, start: number): number | undefined {
  const number = /-?\d+(?:\.\d+)?(?:e[+-]?\d+)?/iy;
  number.lastIndex = start;
  if (number.test(text)) return number.lastIndex;
  const quote = /(\\*)"/y;
  quote.lastIndex = start;
  const depth = quote.exec(text)?.[1]?.length;
  if (depth === undefined) return undefined;
  const next = /(\\*)"/g;
  next.lastIndex = quote.lastIndex;
  for (let found = next.exec(text); found; found = next.exec(text)) {
    if ((found[1] ?? "").length % (2 * (depth + 1)) === depth) return next.lastIndex;
  }
  return text.length;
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
  params?: { text?: string; value?: string; key?: string };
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
  if (
    /keyboard|^(?:type|fill|press)$/i.test(event.method ?? "") ||
    /^(?:Type|Fill|Press) "/.test(event.title ?? "")
  ) {
    for (const name of ["text", "value", "key"] as const) {
      if (event.params?.[name] !== undefined) event.params[name] = hidden;
    }
    if (event.title) event.title = event.title.replace(/".*"/s, `"${hidden}"`);
  }
  return event;
}

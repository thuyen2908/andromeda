import { readFileSync } from "node:fs";
import { join } from "node:path";

// The tags `@toggle-on:` and `@toggle-off:`, see docs/decisions/settings-in-tests.md

interface Switch {
  /** As the portal shows it, such as "Add / Edit Past Appts". */
  label: string;
  /** As the app knows it, such as "appointments.isAllowAppointmentPriorToCurrentDate". */
  name: string;
  on: boolean;
  /** The name inside says the opposite of the label. */
  opposite?: true;
}

const list: Record<string, Switch[]> = JSON.parse(
  readFileSync(join(import.meta.dirname, "../default-switches.json"), "utf8"),
);

/** The path of the answer that brings the switches to the web app and to the Android app. */
export const profilePath = "/company-profile/get-company-profile";

const slug = (text: string) =>
  text
    .toLowerCase()
    .replaceAll(/[^a-z\d]+/g, "-")
    .replaceAll(/^-|-$/g, "");

/** A label that is there twice gets the page of the portal in front, or the group when both are on one page. */
const all = Object.entries(list).flatMap(([tab, switches]) =>
  switches.map((one) => {
    const group = (one.name.split(".")[0] ?? "").replaceAll(/[A-Z]/g, " $&");
    const names = ["", tab.split(" > ").at(-1), group].map((front) => slug(`${front} ${one.label}`));
    return { ...one, names };
  }),
);
/** Each switch by its name in a tag, such as "add-edit-past-appts". */
export const switches = new Map(
  all.map((one) => [
    one.names.find((name, place) => all.filter(({ names }) => names[place] === name).length === 1) ?? "",
    one,
  ]),
);

/** What a case wants, in the words of the app. `value` is already turned around for an `opposite` switch. */
export interface Change {
  label: string;
  name: string;
  value: boolean;
}

const valueOf = ({ opposite }: Switch, on: boolean) => on !== (opposite ?? false);

/** One tag for each switch, such as "toggle-on:a" and "toggle-on:b" for "toggle-on:a,b". Other tags stay as they are. */
export function singleTags(tag: string): string[] {
  const [, start = "", names = ""] = /^(@?toggle-(?:on|off):)(.*)$/.exec(tag) ?? [];
  return start ? names.split(",").map((name) => start + name) : [tag];
}

/** Reads the switches from the tags of a case. */
export function changesOf(tags: string[]): Change[] {
  const wanted = new Map<string, boolean>();
  for (const tag of tags.flatMap(singleTags)) {
    const [, state, name = ""] = /^@toggle-(on|off):(.*)$/.exec(tag) ?? [];
    if (!state) continue;
    if (!switches.has(name)) {
      const longer = [...switches.keys()].filter((key) => name && key.endsWith(`-${name}`));
      throw new Error(
        `${tag}: no switch has the name "${name}". ${longer.length > 0 ? `Did you mean ${longer.join(" or ")}?` : 'It is the label in default-switches.json, in small letters with "-".'}`,
      );
    }
    const on = state === "on";
    if (wanted.has(name) && wanted.get(name) !== on)
      throw new Error(`"${name}" cannot be on and off in one case.`);
    wanted.set(name, on);
  }
  return [...wanted].flatMap(([key, on]) => {
    const one = switches.get(key);
    return one ? { label: one.label, name: one.name, value: valueOf(one, on) } : [];
  });
}

/** Where a switch is in the answer of the server, such as in `appointments`. */
function find(profile: unknown, name: string): { group: Record<string, unknown>; key: string } | undefined {
  const keys = name.split(".");
  const key = keys.pop() ?? "";
  let group = profile;
  for (const part of keys) group = isGroup(group) ? group[part] : undefined;
  return isGroup(group) && typeof group[key] === "boolean" ? { group, key } : undefined;
}
const isGroup = (value: unknown): value is Record<string, unknown> =>
  typeof value === "object" && value !== null;

export const isSet = (profile: unknown, { name, value }: Change): boolean => {
  const place = find(profile, name);
  return place?.group[place.key] === value;
};

/** Changes the switches in the answer of the server. Everything else stays. */
export function applyChanges(profile: unknown, changes: Change[]): void {
  for (const { label, name, value } of changes) {
    const place = find(profile, name);
    if (!place)
      throw new Error(
        `The app no longer gets the switch "${label}" as ${name}. Repair its name in default-switches.json.`,
      );
    place.group[place.key] = value;
  }
}

/** The switches that somebody has moved in the portal since the list was made. */
export const differences = (profile: unknown): string[] =>
  [...switches].flatMap(([key, one]) => {
    const place = find(profile, one.name);
    if (!place) return `${key} is missing`;
    return place.group[place.key] === valueOf(one, one.on) ? [] : `${key} is ${one.on ? "off" : "on"}`;
  });

let isCompared = false;
/** Says it once, and fails nothing, because most cases do not depend on them. */
export function sayDifferences(profile: unknown): void {
  if (isCompared) return;
  isCompared = true;
  const found = differences(profile);
  if (found.length === 0) return;
  const text = `The store differs from default-switches.json in ${found.length} switches: ${found.join(", ")}.`;
  // GitHub shows a warning on the page of the run.
  console.log(process.env["GITHUB_ACTIONS"] ? `::warning title=Switches of the store::${text}` : text);
}

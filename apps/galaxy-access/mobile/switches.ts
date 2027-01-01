import { mkdtempDisposable, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { DatabaseSync } from "node:sqlite";
import { setTimeout as wait } from "node:timers/promises";

import { execa } from "execa";

import { applyChanges, type Change, isSet, sayDifferences } from "../shared/switches.ts";
import { adb, adbProgram, adminPort } from "./emulator.ts";

// The app keeps the switches in a database on the phone, see docs/decisions/settings-in-tests.md
const app = "app.xsofts.pos.staging";
const table = "company_profiles";
const trigger = "andromeda_switches";

/** How this phone runs a command as admin, or nothing when it cannot. */
async function adminOf(device: string): Promise<((command: string) => string) | undefined> {
  const ways = [
    (command: string) => command,
    (command: string) => `echo "${command}" | nc 127.0.0.1 ${adminPort}`, // The browser phone.
  ];
  for (const way of ways) {
    // oxlint-disable-next-line no-await-in-loop -- the second one only when the first does not work
    const answer = await adb("-s", device, "shell", `${way("id -u")} 2>/dev/null || true`);
    if (answer === "0") return way;
  }
  return undefined;
}

/**
 * Asks for admin rights, which the cases with switches need, and removes what a killed run has left in the app.
 * Call it before Maestro connects, because it starts the connection to the phone again.
 */
export async function prepareSwitches(device: string): Promise<void> {
  // A phone with the Play Store never gives them. That is fine for all other cases.
  if (!(await adminOf(device))) {
    if ((await adb("-s", device, "shell", "getprop", "ro.debuggable")) !== "1") return;
    await adb("-s", device, "root");
    const end = Date.now() + 30_000;
    // oxlint-disable no-await-in-loop -- asks again until the connection is back
    while (!(await adminOf(device).catch(() => undefined))) {
      if (Date.now() > end) throw new Error("The phone did not come back after `adb root`.");
      await wait(500);
    }
    // oxlint-enable no-await-in-loop
  }
  await editDatabase(device, dropTriggers);
}

/** Gives the app other switches, and returns what puts the old ones back. The app is stopped after both. */
export async function setSwitches(device: string, changes: Change[]): Promise<() => Promise<void>> {
  const before = new Map<unknown, string>();
  await editDatabase(device, (db) => {
    for (const { id, json } of rows(db)) {
      before.set(id, json);
      const profile: unknown = JSON.parse(json);
      sayDifferences(profile);
      applyChanges(profile, changes); // Says it when a switch is not there.
    }
    const values = changes.map(({ name, value }) => `'$.${name}', json('${value}')`).join(", ");
    db.exec(`UPDATE ${table} SET json = json_set(json, ${values})`);
    // The app gets the switches again at each start and writes over ours, so the database puts ours back.
    for (const event of ["INSERT", "UPDATE"])
      db.exec(`CREATE TRIGGER ${trigger}_${event} AFTER ${event} ON ${table}
        WHEN NEW.json IS NOT json_set(NEW.json, ${values})
        BEGIN UPDATE ${table} SET json = json_set(json, ${values}) WHERE id = NEW.id; END`);
  });
  if (before.size === 0) throw new Error("The app has no switches on this phone. Is it activated?");

  return async () => {
    const lost = new Set<string>();
    let count = 0;
    await editDatabase(device, (db) => {
      dropTriggers(db); // First, because they would change the old values again.
      for (const { id, json } of rows(db)) {
        count += 1;
        const profile: unknown = JSON.parse(json);
        for (const change of changes) if (!isSet(profile, change)) lost.add(change.label);
        const old = before.get(id);
        if (old !== undefined) db.prepare(`UPDATE ${table} SET json = ? WHERE id = ?`).run(old, toId(id));
      }
    });
    // Otherwise a case could pass with the wrong store.
    if (count === 0 || lost.size > 0)
      throw new Error(`The app did not keep these switches: ${[...lost].join(", ") || "all"}.`);
  };
}

const toId = (id: unknown) => (typeof id === "number" ? id : String(id));

const rows = (db: DatabaseSync) =>
  db
    .prepare(`SELECT id, json FROM ${table}`)
    .all()
    .map(({ id, json }) => ({ id, json: String(json) }));

function dropTriggers(db: DatabaseSync): void {
  for (const event of ["INSERT", "UPDATE"]) db.exec(`DROP TRIGGER IF EXISTS ${trigger}_${event}`);
}

/** Stops the app, and changes the database that holds the switches. Does nothing when the app has never been opened. */
async function editDatabase(device: string, edit: (db: DatabaseSync) => void): Promise<void> {
  const asAdmin = await adminOf(device);
  if (!asAdmin)
    throw new Error(
      'This case changes switches of the store, and this phone does not allow it. Create one in Android Studio, Device Manager, with a system image "Google APIs", and not "Google Play". See docs/onboarding.md.',
    );
  await adb("-s", device, "shell", "am", "force-stop", app);
  const find = asAdmin(`find /data/data/${app} -name '*.db*' -size +0 -exec stat -c '%s %n' {} +`);
  const found = await adb("-s", device, "shell", `${find} || true`);
  const sizes = new Map(
    [...found.matchAll(/^(\d+) (\/.+?)\r?$/gm)].map(([, size, name = ""]) => [name, Number(size)]),
  );
  for (const file of [...sizes.keys()].filter((name) => name.endsWith(".db"))) {
    // oxlint-disable no-await-in-loop -- there are only two
    await using folder = await mkdtempDisposable(join(tmpdir(), "andromeda-"));
    const copy = join(folder.path, "copy.db");
    // What the app wrote last is still in the second file. SQLite joins them when it opens the copy.
    for (const end of ["", "-wal"]) {
      const size = sizes.get(file + end);
      if (size === undefined) continue;
      const { stdout } = await execa(adbProgram, ["-s", device, "exec-out", asAdmin(`cat '${file}${end}'`)], {
        encoding: "buffer",
        stripFinalNewline: false,
        timeout: 60_000,
      }).catch(() => {
        // Never the error itself: it holds what came so far, and everyone can read the log on GitHub.
        throw new Error("Could not read the app's database from the phone.");
      });
      // Half a file would go back to the phone, and the app would lose what it wrote last.
      if (stdout.length !== size)
        throw new Error(`Got ${stdout.length} of ${size} bytes of the app's database from the phone.`);
      await writeFile(copy + end, stdout);
    }
    if (!editCopy(copy, edit)) continue;
    const there = "/data/local/tmp/andromeda.db";
    await adb("-s", device, "push", copy, there);
    // `cat` keeps the owner and the label of the file, which the app needs to open it.
    await adb(
      "-s",
      device,
      "shell",
      asAdmin(`cat ${there} > '${file}' && rm -f '${file}-wal' '${file}-shm' ${there}`),
    );
    // oxlint-enable no-await-in-loop
  }
}

function editCopy(copy: string, edit: (db: DatabaseSync) => void): boolean {
  const db = new DatabaseSync(copy);
  try {
    if (!db.prepare("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?").get(table)) return false;
    edit(db);
    db.exec("PRAGMA wal_checkpoint(TRUNCATE)");
    return true;
  } finally {
    db.close();
  }
}

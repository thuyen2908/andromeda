import type { DatabaseSync } from "node:sqlite";
import { setTimeout as wait } from "node:timers/promises";

import { applyChanges, type Change, isSet, sayDifferences } from "../shared/switches.ts";
import { adminOf, editDatabase } from "./database.ts";
import { adb } from "./emulator.ts";

// The app keeps the switches in a database on the phone, see docs/decisions/settings-in-tests.md
const table = "company_profiles";
const trigger = "andromeda_switches";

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

import { mkdtempDisposable, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { DatabaseSync } from "node:sqlite";

import { execa } from "execa";

import { adb, adbProgram, adminPort } from "./emulator.ts";

// The app keeps what it gets from the server in a database on the phone, and only an admin of the phone can read it.
const app = "app.xsofts.pos.staging";

/** How this phone runs a command as admin, or nothing when it cannot. */
export async function adminOf(device: string): Promise<((command: string) => string) | undefined> {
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

/** Stops the app, and changes its database. Does nothing when the app has never been opened. */
export async function editDatabase(device: string, edit: (db: DatabaseSync) => void): Promise<void> {
  await useDatabase(device, edit, true);
}

/** Reads the database while the app is running, so it can fail when the app writes at that moment. */
export async function readDatabase(device: string, read: (db: DatabaseSync) => void): Promise<void> {
  if (!(await useDatabase(device, read, false))) throw new Error("The app has no database of the store.");
}

/** Returns whether there is a database of the store. */
async function useDatabase(
  device: string,
  work: (db: DatabaseSync) => void,
  save: boolean,
): Promise<boolean> {
  const asAdmin = await adminOf(device);
  if (!asAdmin)
    throw new Error(
      'This needs a phone that gives our tests admin rights. Create one in Android Studio, Device Manager, with a system image "Google APIs", and not "Google Play". See docs/onboarding.md.',
    );
  if (save) await adb("-s", device, "shell", "am", "force-stop", app);
  const find = asAdmin(`find /data/data/${app} -name '*.db*' -size +0 -exec stat -c '%s %n' {} +`);
  const found = await adb("-s", device, "shell", `${find} || true`);
  const sizes = new Map(
    [...found.matchAll(/^(\d+) (\/.+?)\r?$/gm)].map(([, size, name = ""]) => [name, Number(size)]),
  );
  let isThere = false;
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
    if (!openCopy(copy, work)) continue;
    isThere = true;
    if (!save) continue;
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
  return isThere;
}

/** Returns whether it is the database of the store. The app has a small one of its own too. */
function openCopy(copy: string, work: (db: DatabaseSync) => void): boolean {
  const db = new DatabaseSync(copy);
  try {
    if (!db.prepare("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'employees'").get())
      return false;
    work(db);
    db.exec("PRAGMA wal_checkpoint(TRUNCATE)");
    return true;
  } finally {
    db.close();
  }
}

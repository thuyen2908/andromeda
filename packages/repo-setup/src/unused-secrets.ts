// Names the secrets in fnox.toml that no other file of the repo mentions. An old key that nobody uses is only a risk.
import { readFile } from "node:fs/promises";

import { execa } from "execa";

export function unusedSecrets(config: string, otherFiles: string): string[] {
  const [secrets = ""] = /^ *\[secrets\][^]*?(?=^\[|(?![^]))/m.exec(config) ?? [];
  const names = [...secrets.matchAll(/^\s*["']?([\w-]+)["']?\s*=/gm)].map(([, name = ""]) => name);
  // One for each person who may open the reports. packages/report-site/src/people.ts finds them by the start of the name.
  const others = names.filter((name) => !name.startsWith("REPORT_"));
  return others.filter((name) => !new RegExp(`\\b${name}\\b`).test(otherFiles));
}

if (import.meta.main) {
  // Every line of every text file that git knows. mise starts this in the top folder.
  const files = ["--", ".", ":!fnox.toml", ":!pnpm-lock.yaml"];
  const { stdout: mentions } = await execa("git", ["grep", "-hI", "", ...files]);
  const unused = unusedSecrets(await readFile("fnox.toml", "utf8"), mentions);
  if (unused.length > 0) {
    console.error(`No file uses these secrets: ${unused.join(", ")}.`);
    console.error(
      "Remove them, or say on a page what they are for. See docs/decisions/encrypted-secrets.md.",
    );
    process.exitCode = 1;
  }
}

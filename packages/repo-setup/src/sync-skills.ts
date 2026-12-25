// Claude Code reads skills only from .claude/skills, and a symlink there breaks on Windows clones.
// So the shared skills are copied. The copy is ignored by git.
import { cpSync, existsSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { join, resolve } from "node:path";

export function syncSkills(root: string): string[] {
  const source = join(root, ".agents", "skills");
  const target = join(root, ".claude", "skills");
  // Remembers what we copied, so a renamed skill is removed but a developer's own skill never is.
  const listFile = join(target, ".synced.json");

  const names = readdirSync(source, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name);
  const previous: string[] = existsSync(listFile) ? JSON.parse(readFileSync(listFile, "utf8")) : [];

  const clash = names.find((name) => !previous.includes(name) && existsSync(join(target, name)));
  if (clash) {
    throw new Error(
      `.claude/skills/${clash} already exists and is not ours. Rename or remove it, then run again.`,
    );
  }

  mkdirSync(target, { recursive: true });
  for (const name of previous) rmSync(join(target, name), { recursive: true, force: true });
  for (const name of names) cpSync(join(source, name), join(target, name), { recursive: true });
  writeFileSync(listFile, JSON.stringify(names));
  return names;
}

if (import.meta.main) {
  const names = syncSkills(resolve(import.meta.dirname, "../../.."));
  console.log(`Copied ${names.length} skills to .claude/skills: ${names.join(", ")}`);
}

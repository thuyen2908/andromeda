// Stops a pull request whose description misses a part of the template. GitHub runs this on every pull request.
// "What we learned" is the reason: an agent that forgets it takes its knowledge along when its session ends.
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

/** Names the parts of the template that are missing or empty in the description. */
export function missingParts(template: string, description: string): string[] {
  const parts = [...template.matchAll(/^## (.+)$/gm)].map(([, name = ""]) => name.trim());
  // A comment of the template is not an answer. Without the `$`, one that nobody closed would count as text.
  const text = description.replaceAll("\r\n", "\n").replaceAll(/<!--[\s\S]*?(?:-->|$)/g, "");
  return parts.filter((part) => {
    const [, after] = `\n${text}`.split(`\n## ${part}\n`);
    return !after?.split("\n## ")[0]?.trim();
  });
}

if (import.meta.main) {
  const template = readFileSync(
    resolve(import.meta.dirname, "../../../.github/pull_request_template.md"),
    "utf8",
  );
  const missing = missingParts(template, process.env["DESCRIPTION"] ?? "");
  if (missing.length > 0) {
    console.error(
      `The description has nothing under: ${missing.join(", ")}. Fill it in with \`gh pr edit <number> --body-file <file>\`, see docs/pull-requests.md#description. This check then runs again by itself.`,
    );
    process.exitCode = 1;
  }
}

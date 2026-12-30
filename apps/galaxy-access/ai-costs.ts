// Says which model did each AI case of a run and what that cost, as a table in Markdown. The workflow "Tests" shows it.
import { appendFileSync, globSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";

const money = (dollars: number) => `about $${dollars.toFixed(3)}`;

/** Reads the notes "What the AI saw", see `finish` in ai/agent.ts. Returns nothing when AI did no case. */
export function costTable(notes: { platform: string; text: string }[]): string {
  const rows = notes.flatMap(({ platform, text }) => {
    const [, model = "", price = ""] = /AI: \d+ questions to (.*) for \$([\d.]+)$/m.exec(text) ?? [];
    return model ? [{ name: text.split("\n")[0] ?? "", platform, model, price: Number(price) }] : [];
  });
  if (rows.length === 0) return "";
  const total = rows.reduce((sum, { price }) => sum + price, 0);
  const lines = rows
    // The name is from a feature file, and a "|" in it would make another column.
    .map(({ name, platform, model, price }) => [name.replaceAll("|", "/"), platform, model, money(price)])
    .map((cells) => `| ${cells.join(" | ")} |`)
    .toSorted();
  return [
    "| AI case | On | Model | One run |",
    "| --- | --- | --- | --- |",
    ...lines,
    `| All of them | | | ${money(total)} |`,
  ].join("\n");
}

if (import.meta.main) {
  const reports = resolve(import.meta.dirname, "../../reports");
  const files = globSync("{web,android}*/files/*/what-the-ai-saw.txt", { cwd: reports });
  const table = costTable(
    files.map((file) => ({
      platform: file.startsWith("web") ? "web" : "android",
      text: readFileSync(join(reports, file), "utf8"),
    })),
  );
  console.log(table || "AI did no case.");
  const { GITHUB_OUTPUT, GITHUB_STEP_SUMMARY } = process.env;
  if (GITHUB_OUTPUT) appendFileSync(GITHUB_OUTPUT, `table<<END_OF_TABLE\n${table}\nEND_OF_TABLE\n`);
  if (GITHUB_STEP_SUMMARY && table) appendFileSync(GITHUB_STEP_SUMMARY, `\n${table}\n`);
}

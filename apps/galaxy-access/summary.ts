// Prints the notes of every failed case as Markdown, for the page of a run on GitHub.
import { globSync, readFileSync } from "node:fs";
import { resolve } from "node:path";

const files = globSync("reports/web/files/*/what-happened.txt", {
  cwd: resolve(import.meta.dirname, "../.."),
});
for (const file of files) {
  const [title, ...notes] = readFileSync(resolve(import.meta.dirname, "../..", file), "utf8").split("\n");
  console.log(`## ❌ ${title}\n\n\`\`\`\`text\n${notes.join("\n").trim()}\n\`\`\`\`\n`);
}
if (files.length === 0)
  console.log("No case left notes, so the tests did not start. See the log of the job.\n");
console.log(
  `Video, screenshots and the text of the page: \`gh run download ${process.env["RUN"] ?? "<run>"} --name web --dir reports/github\``,
);

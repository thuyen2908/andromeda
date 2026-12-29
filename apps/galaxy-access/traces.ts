import { globSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { basename, join } from "node:path";

import { cleanTrace } from "./shared/trace.ts";

interface Attachment {
  name: string;
  source: string;
  type: string;
}
interface Step {
  attachments: Attachment[];
  steps: Step[];
}
interface Result extends Step {
  uuid: string;
}

const isTrace = ({ type }: Attachment) => type === "application/vnd.allure.playwright-trace";

/**
 * Moves the trace of every failed case to `traces/`, without its secrets. What Playwright and Allure have written is deleted,
 * because everyone can download the files of a run on GitHub. The job encrypts `traces/`, and only the report shows them.
 */
export function handOverTraces(reports: string, secrets: string[]): void {
  const raw = new Set(globSync("files/**/trace.zip", { cwd: reports }));
  try {
    for (const file of globSync("results/*-result.json", { cwd: reports })) {
      const place = join(reports, file);
      const result: Result = JSON.parse(readFileSync(place, "utf8"));
      const traces = takeTraces(result);
      // By the names in the results, because Allure chooses them.
      for (const { source } of traces) raw.add(join("results", basename(source)));
      const [trace] = traces;
      if (!trace) continue;
      try {
        const cleaned = cleanTrace(readFileSync(join(reports, "results", trace.source)), secrets);
        mkdirSync(join(reports, "traces"), { recursive: true });
        writeFileSync(join(reports, "traces", `${result.uuid}.zip`), cleaned);
      } catch {
        // Not the error, because one of a broken line shows a part of it.
        const source = `${result.uuid}-attachment.txt`;
        const reason = "This trace could not be cleaned, or a secret was left in it. So it was deleted.\n";
        writeFileSync(join(reports, "results", source), reason);
        result.attachments.push({ name: "Why there is no trace", source, type: "text/plain" });
        console.log(`::warning::There is no trace of ${basename(file)}. ${reason}`);
      }
      writeFileSync(place, JSON.stringify(result));
    }
  } finally {
    // Also when something above went wrong. Our own ones are in `traces/`.
    for (const file of globSync("results/*-attachment.zip", { cwd: reports })) raw.add(file);
    for (const file of raw) rmSync(join(reports, file), { force: true });
  }
}

function takeTraces(step: Step): Attachment[] {
  const found = [
    ...(step.attachments ?? []).filter((attachment) => isTrace(attachment)),
    ...(step.steps ?? []).flatMap((inner) => takeTraces(inner)),
  ];
  step.attachments = (step.attachments ?? []).filter((attachment) => !isTrace(attachment));
  // Allure makes a step for each attachment, and an empty one would only confuse.
  step.steps = (step.steps ?? []).filter((inner) => !("name" in inner && inner.name === "trace"));
  return found;
}

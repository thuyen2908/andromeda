// Draws our own part of the dashboard, above the charts of Allure. How it works: docs/decisions/evidence-and-reports.md#the-dashboard
import { icon, makeOurs, overview, text } from "./page.ts";
import type { UnknownError } from "./remind.ts";
import { type History, isOn, platforms, type Run, sum } from "./runs.ts";

interface Feature {
  name: string;
  prefix: string;
  /** Its cases that run or can be automated now. */
  total: number;
  /** The numbers of journeys that run, but still have open parts. They are not done. */
  inPart: string[];
}
interface Case {
  number: string;
  name: string;
  platform: string;
  good: boolean;
  seconds: number;
  message: string;
}
interface Recent {
  run: number;
  time: number;
  /** By number and platform. */
  cases: Map<string, Case>;
}

/** The features of the table in overview.md. The total counts the numbers in the specs, also with `@todo`, but not with `@blocked` or `@skip`. */
export function readFeatures(overviewPage: string, specs: string): Feature[] {
  const tagLines = specs.match(/^ *@[A-Z]+-\d.*/gm) ?? [];
  const counted = tagLines.filter((tags) => !/@(?:blocked|skip)\b/.test(tags));
  const numbers = new Set(counted.flatMap((tags) => /@[A-Z]+-\d+/.exec(tags)?.[0] ?? []));
  const inPart = specs
    .split(/^(?= *@[A-Z]+-\d)/m)
    .filter((one) => /^ *# *Not automated yet/im.test(one))
    .flatMap((one) => /@([A-Z]+-\d+)/.exec(one)?.[1] ?? []);
  const rows = [...overviewPage.matchAll(/^\| `([\w-]+)` \| `([A-Z]+)` \|/gm)];
  return rows.map(([, name = "", prefix = ""]) => ({
    name: name.charAt(0).toUpperCase() + name.slice(1).replaceAll("-", " "),
    prefix,
    total: [...numbers].filter((number) => number.startsWith(`@${prefix}-`)).length,
    inPart: inPart.filter((number) => number.startsWith(`${prefix}-`)),
  }));
}

const keyOf = ({ number, name, platform }: Case) => `${number || name} ${platform}`;

/** One line of Allure's history is one run. */
function readHistory(line: string): Recent {
  const { name: title, timestamp, testResults }: History = JSON.parse(line);
  const cases = Object.values(testResults)
    .filter(({ status }) => status !== "skipped")
    .map(({ name, status, duration = 0, message = "", labels = [] }): Case => {
      const tags = labels.filter((label) => label.name === "tag").map(({ value = "" }) => value);
      const number = tags.find((tag) => /^[A-Z]+-\d+$/.test(tag)) ?? "";
      return {
        number,
        name,
        platform: platforms.find(({ id }) => isOn(id, labels))?.name ?? "",
        good: status === "passed",
        seconds: duration / 1000,
        message,
      };
    });
  return {
    run: Number(/\d+$/.exec(title)?.[0]),
    time: timestamp,
    cases: new Map(cases.map((one) => [keyOf(one), one])),
  };
}

const time = (seconds: number) =>
  seconds < 60 ? `${Math.round(seconds)}s` : `${Math.floor(seconds / 60)}m ${Math.floor(seconds % 60)}s`;
const day = (date: string) =>
  new Date(date).toLocaleDateString("en-GB", { day: "numeric", month: "short", timeZone: "UTC" });
const percent = (part: number, whole: number) => (whole > 0 ? (part / whole) * 100 : 0);

const card = (title: string, note: string, body: string, wide = true) =>
  `<section class="ours${wide ? " wide" : ""}"><h2>${title}</h2><p>${note}</p>${body}</section>`;
/** The mouse shows `lines`. */
const tip = (...lines: string[]) => `data-tip="${text(lines.filter(Boolean).join("\n"))}"`;
const bar = (part: number, most: number, says: string) =>
  `<span class="bar">${part > 0 ? `<i style="width:${percent(part, most).toFixed(1)}%"></i>` : ""}<em>${says}</em></span>`;
const meter = (part: number, whole: number) =>
  `<span class="meter"><i style="width:${percent(part, whole).toFixed(1)}%"></i></span>`;

function progress(features: Feature[], newest: Recent): string {
  const numbers = [...new Set([...newest.cases.values()].map(({ number }) => number))];
  const rows = features
    .map((feature) => {
      const running = numbers.filter((number) => number.startsWith(`${feature.prefix}-`));
      const part = running.filter((number) => feature.inPart.includes(number)).length;
      // A case can be here before the list has it.
      return {
        ...feature,
        done: running.length - part,
        part,
        total: Math.max(feature.total, running.length),
      };
    })
    .toSorted((a, b) => b.total - a.total);
  const done = rows.reduce((all, row) => all + row.done, 0);
  const part = rows.reduce((all, row) => all + row.part, 0);
  const total = rows.reduce((all, row) => all + row.total, 0);
  const list = rows.map((row) => {
    const says = `${row.name}: ${row.done} of ${row.total} cases, ${Math.round(percent(row.done, row.total))}%${row.part > 0 ? `, and ${row.part} in part` : ""}`;
    return `<li ${tip(says)}><span>${row.name}</span>${meter(row.done, row.total)}<em>${row.done} / ${row.total}</em></li>`;
  });
  return card(
    "Progress",
    "Test cases that run by themselves",
    `<div class="split"><div class="hero"><b>${done}</b> of ${total} cases<small>${Math.round(percent(done, total))}% are automated</small>${part > 0 ? `<small>${part} more in part</small>` : ""}${meter(done, total)}</div><ul class="features">${list.join("")}</ul></div>`,
  );
}

function failing(recent: Recent[], newest: Recent): string {
  const title = "Failing the longest";
  const most = 7;
  const rows = [...newest.cases.values()]
    .filter(({ good }) => !good)
    .map((one) => {
      const before = recent.map(({ run, cases }) => ({ run, was: cases.get(keyOf(one)) }));
      // A run without the case says nothing, for example when its platform could not start.
      const bad = before.slice(before.findLastIndex(({ was }) => was?.good) + 1).filter(({ was }) => was);
      return { one, before, runs: bad.length, since: bad[0]?.run };
    })
    .toSorted((a, b) => b.runs - a.runs);
  if (rows.length === 0) return card(title, "Cases that failed in the newest run", "Nothing failed 🎉");
  const list = rows.slice(0, most).map(({ one, before, runs, since }) => {
    const squares = before.map(({ run, was }) => {
      if (!was) return `<i class="none" ${tip(`Run ${run}: did not run`)}></i>`;
      return `<i class="${was.good ? "good" : "bad"}" ${tip(`Run ${run}: ${was.good ? "passed" : "failed"}`)}></i>`;
    });
    return `<tr ${tip(one.message.slice(0, 300))}><td><b>${text(one.number)}</b> ${text(one.name)}</td><td>${text(one.platform)}</td><td><span class="squares">${squares.join("")}</span></td><td>${runs === 1 ? "New" : `Run ${since}`}</td></tr>`;
  });
  const others = rows.length - most;
  return card(
    title,
    `Cases that failed in the newest run, and how they did in the last ${recent.length} runs`,
    `<table><thead><tr><th>Case</th><th>Platform</th><th>Last runs</th><th>Fails since</th></tr></thead><tbody>${list.join("")}</tbody></table>${others > 0 ? `<p>${others} more failed, see <a href="../runs/${newest.run}/">the report</a>.</p>` : ""}`,
  );
}

const unknown = "Another reason";
/** The first one that fits counts. Add a line when a new kind of error comes often. "Publish reports" creates a ticket for that, see `remind.ts`. */
const reasons: [string, RegExp][] = [
  ["Test tool stopped", /Maestro has stopped|has been closed/],
  ["The app showed an error", /The app says: /],
  ["App did not load", /did not load|Unable to load|"#1 |hasText: '#1'/],
  ["Something is missing on the screen", /toBeVisible|not visible|There is no |waiting for/],
  ["Wrong text or number", /toHaveText|toHaveValue|toContainText|toHaveCount|toBe\(|toEqual/],
  [unknown, /^/],
];
const reasonOf = ({ message }: Case) => reasons.find(([, sign]) => sign.test(message))?.[0];

/** Two messages are the same when only numbers, times or names in quotes differ. */
const kindOf = (message: string) =>
  (message.split("\n")[0] ?? "").replaceAll(/"[^"]*"|'[^']*'/g, '"..."').replaceAll(/\d+/g, "1");

/** The three that come most often, with their number, such as "4 x Error: ...". */
function mostFrequent(messages: string[]): string[] {
  return [...Map.groupBy(messages, kindOf).values()]
    .toSorted((a, b) => b.length - a.length)
    .slice(0, 3)
    .map((same) => `${same.length} x ${(same[0]?.split("\n")[0] ?? "").slice(0, 200)}`);
}

/** The errors that no group fits, in the newest 10 runs. A run without a report has no line in `history`, but it counts. */
export function unknownErrors(history: string[], runs: Run[]): UnknownError[] {
  // The time in the history is the one of the report, and that can be much later than the tests.
  const starts = new Map(runs.slice(-10).map(({ number, date }) => [number, Date.parse(date)]));
  const all = history.map(readHistory).flatMap(({ run, cases }) => {
    const at = starts.get(run);
    if (at === undefined) return [];
    return [...cases.values()]
      .filter((one) => !one.good && reasonOf(one) === unknown)
      .map((one) => ({ one, seen: { run, at, case: one.number || one.name, platform: one.platform } }));
  });
  return [...Map.groupBy(all, ({ one }) => kindOf(one.message))].map(([kind, same]) => ({
    kind,
    message: same.at(-1)?.one.message ?? "",
    seen: same.map(({ seen }) => seen),
  }));
}

function problems(recent: Recent[]): string {
  const all = recent.flatMap(({ cases }) => [...cases.values()]);
  const counted = platforms.map(({ name: platform }) => {
    const ofPlatform = all.filter((one) => one.platform === platform);
    const bad = ofPlatform.filter(({ good }) => !good);
    const found = Map.groupBy(bad, reasonOf);
    const counts = reasons.map(([reason]) => {
      const messages = (found.get(reason) ?? []).map(({ message }) => message);
      return { reason, count: messages.length, says: mostFrequent(messages) };
    });
    return { platform, share: percent(bad.length, ofPlatform.length), counts };
  });
  const most = Math.max(1, ...counted.flatMap(({ counts }) => counts.map(({ count }) => count)));
  const lists = counted.map(({ platform, share, counts }) => {
    const rows = counts.map(
      ({ reason, count, says }) =>
        `<li${count > 0 ? ` ${tip(...says)}` : ""}><span>${reason}</span>${bar(count, most, `${count}`)}</li>`,
    );
    return `<div><h3>${text(platform)}<small>${share.toFixed(1)}% of its cases failed</small></h3><ul class="bars">${rows.join("")}</ul></div>`;
  });
  return card(
    "Problems by platform",
    `Failed cases in the last ${recent.length} runs, by their reason. The mouse shows the errors`,
    `<div class="pair">${lists.join("")}</div>`,
    false,
  );
}

function slowest(recent: Recent[], newest: Recent): string {
  const rows = [...newest.cases.values()].toSorted((a, b) => b.seconds - a.seconds).slice(0, 8);
  const list = rows.map((one) => {
    const before = recent
      .filter(({ run }) => run !== newest.run)
      .flatMap(({ cases }) => cases.get(keyOf(one))?.seconds ?? [])
      .toSorted((a, b) => a - b);
    const usual = before[Math.floor(before.length / 2)];
    const says = [one.name, `${one.platform}: ${time(one.seconds)}`];
    if (usual !== undefined) says.push(`Usual time: ${time(usual)}`);
    return `<li ${tip(...says)}><span><b>${text(one.number)}</b> ${text(one.name)}, ${text(one.platform)}</span>${bar(one.seconds, rows[0]?.seconds ?? 0, time(one.seconds))}</li>`;
  });
  return card(
    "Slowest cases",
    "In the newest run. The mouse shows the usual time of a case",
    `<ul class="bars named">${list.join("")}</ul>`,
    false,
  );
}

/** One column for each run, or for each month when there are too many to see. */
function allRuns(runs: Run[], kept: Set<number>): string {
  const byMonth = runs.length > 120;
  const groups = [
    ...Map.groupBy(runs, ({ number, date }) => (byMonth ? date.slice(0, 7) : `Run ${number}`)),
  ].map(([label, group]) => {
    const average = (what: "passed" | "failed") =>
      group.reduce((all, run) => all + sum(run, what), 0) / group.length;
    return { label, group, passed: average("passed"), failed: average("failed") };
  });
  const highest = Math.max(1, ...groups.map(({ passed, failed }) => passed + failed));
  const step = [1, 2, 5, 10, 20, 50, 100, 200, 500].find((size) => highest / size <= 7) ?? 1000;
  const top = Math.ceil(highest / step) * step;
  const columns = groups.map(({ label, group, passed, failed }) => {
    // At least a thin line, so that nobody misses a single failure.
    const red =
      failed > 0
        ? `<i class="bad" style="height:${Math.max(1.5, percent(failed, top)).toFixed(1)}%"></i>`
        : "";
    const green = passed > 0 ? `<i class="good" style="height:${percent(passed, top).toFixed(1)}%"></i>` : "";
    const [run] = group;
    if (byMonth || !run) {
      const says = `Average: ${Math.round(passed)} passed, ${failed.toFixed(1)} failed`;
      return `<li ${tip(`${label}, ${group.length} runs`, says)}><a>${red}${green}</a></li>`;
    }
    const { web, android } = run.platforms;
    const opens = kept.has(run.number);
    const says = [
      `${label}, ${day(run.date)}`,
      `Web: ${web.failed} failed, ${web.passed} passed`,
      `Android: ${android.failed} failed, ${android.passed} passed`,
      opens ? "Click for the report" : "",
    ];
    const link = opens ? ` href="../runs/${run.number}/" aria-label="Report of run ${run.number}"` : "";
    return `<li ${tip(...says)}><a${link}>${red}${green}</a></li>`;
  });
  const lines = Array.from({ length: top / step + 1 }, (_, index) => index * step);
  return card(
    "All runs so far",
    `${runs.length} full ${runs.length === 1 ? "run" : "runs"}. The newest ones open their report`,
    `<div class="plot"><div>${lines.map((line) => `<span style="bottom:${percent(line, top)}%">${line}</span>`).join("")}</div><ol>${columns.join("")}</ol></div>
<div class="ends"><span>${groups[0]?.label ?? ""}</span><span>${groups.length > 1 ? groups.at(-1)?.label : ""}</span></div>
<div class="legend"><span><i class="good"></i>Passed</span><span><i class="bad"></i>Failed</span></div>`,
  );
}

function header(newest: Run, repo: string): string {
  const passed = sum(newest, "passed");
  const states = (["web", "android"] as const).map((id) => {
    const { failed, passed: good, job, seconds } = newest.platforms[id];
    const fine = failed === 0 && good > 0 && job === "success";
    const says = failed > 0 ? `${failed} failed` : fine ? "all passed" : "not finished";
    return `<div class="${fine ? "yes" : "no"}">${fine ? "✓" : "✕"} ${id === "web" ? "Web" : "Android"}<small>${says}, ${time(seconds)}</small></div>`;
  });
  return `<header class="top"><img src="../xsofts.webp" alt="XSofts" height="60"><img src="../andromeda.webp" alt="Andromeda" height="60">
<div class="menu"><button popovertarget="menu" aria-label="Menu">☰</button><nav id="menu" popover><a href="../runs/${newest.number}/">Newest report</a><a href="../runs/">All runs</a><a href="https://github.com/${repo}/actions/workflows/tests.yml">Run tests</a></nav></div></header>
<div class="now"><div>Run ${newest.number}<small>${day(newest.date)}, ${newest.date.slice(11, 16)} UTC, commit ${text(newest.commit.slice(0, 7))}</small></div><div>${passed} of ${passed + sum(newest, "failed")}<small>passed</small></div>${states.join("")}</div>`;
}

/** The colors of Allure, so that it follows its switch for light and dark. */
const style = `<style>
.top, .now, .block { margin: 0 32px; font-family: var(--font-family, system-ui); color: var(--color-text-primary); }
.top *, .now *, .block * { box-sizing: border-box; }
.top small, .now small, .block small { display: block; font-size: 13px; font-weight: 400; color: var(--color-text-secondary); }
.top { display: grid; grid-template-columns: 1fr auto 1fr; align-items: center; gap: 16px; padding: 16px 0 4px; }
.top img { display: block; width: auto; }
.menu { justify-self: end; }
/* As wide as the logo on the left, so that both gaps are the same. */
.menu button { display: none; width: 60px; height: 40px; font-size: 20px; line-height: 1; border: 1px solid var(--color-border-default); border-radius: 8px; background: none; color: inherit; cursor: pointer; }
/* A wide window always shows the menu, so the rule of the browser that hides a closed one does not count there. */
.menu nav { display: flex; gap: 8px; position: static; margin: 0; padding: 0; border: 0; background: none; color: inherit; overflow: visible; }
.menu a { padding: 6px 12px; font-size: 14px; text-decoration: none; color: var(--color-text-primary); border: 1px solid var(--color-border-default); border-radius: 8px; }
.menu a:hover { background: var(--color-bg-primary); }
.menu a:last-child { color: #fff; background: var(--color-intent-primary-bg); border-color: transparent; }
.now { display: flex; flex-wrap: wrap; gap: 12px 40px; margin-top: 12px; padding: 12px 20px; font-weight: 600; }
.now, .ours { background: var(--color-bg-primary); border: 1px solid var(--color-border-default); border-radius: 8px; }
.yes { color: var(--color-status-passed-text); } .no { color: var(--color-status-failed-text); }
.block { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; margin-top: 12px; }
.ours { min-width: 0; padding: 0 16px 16px; } .ours.wide { grid-column: 1 / -1; }
.ours h2 { margin: 0 -16px; padding: 8px 16px; font-size: 18px; line-height: 24px; font-weight: 600; border-bottom: 1px solid var(--color-border-default); }
.ours h3 { margin: 0 0 8px; font-size: 15px; font-weight: 600; } .ours b { font-weight: 600; }
.ours p { margin: 10px 0 12px; font-size: 13px; color: var(--color-text-secondary); } .ours p a { color: var(--color-link-text); }
.ours ul, .ours ol { margin: 0; padding: 0; list-style: none; }
.ours em { font-style: normal; font-variant-numeric: tabular-nums; color: var(--color-text-secondary); }
.meter, .meter i, .bar i, .plot i { display: block; }
.meter { height: 8px; border-radius: 4px; overflow: hidden; background: color-mix(in srgb, var(--color-intent-primary-bg) 25%, transparent); }
.meter i { height: 100%; border-radius: 4px; background: var(--color-intent-primary-bg); }
.split { display: grid; grid-template-columns: 220px 1fr; gap: 32px; align-items: center; }
.hero b { display: block; font-size: 48px; line-height: 1.1; } .hero .meter { height: 12px; margin-top: 14px; border-radius: 6px; }
.features { display: grid; grid-template-columns: repeat(auto-fill, minmax(250px, 1fr)); gap: 6px 28px; font-size: 13px; }
.features li { display: grid; grid-template-columns: 110px 1fr 52px; gap: 10px; align-items: center; } .features em { text-align: right; }
.ours table { width: 100%; border-collapse: collapse; font-size: 14px; }
.ours th { padding: 4px 12px 4px 0; text-align: left; font-size: 12px; font-weight: 400; color: var(--color-text-secondary); }
.ours td { padding: 7px 12px 7px 0; border-top: 1px solid var(--color-border-default); }
.squares { display: inline-flex; gap: 3px; } .squares i { width: 14px; height: 14px; border-radius: 3px; }
i.good { background: var(--color-status-passed-bg); } i.bad { background: var(--color-status-failed-bg); } i.none { background: var(--color-border-default); }
.pair { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 20px 32px; }
.bars { display: grid; gap: 9px; font-size: 13px; } .bars li { display: grid; gap: 3px; }
.named li > span:first-child { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.bar { display: flex; align-items: center; gap: 8px; padding-right: 56px; } .bar em { margin-right: -56px; white-space: nowrap; }
.bar i { height: 14px; min-width: 2px; border-radius: 0 4px 4px 0; background: var(--color-status-failed-bg); } .named .bar i { background: var(--color-intent-primary-bg); }
.plot { position: relative; height: 170px; margin: 12px 0 0 34px; }
.plot span { position: absolute; left: 0; right: 0; text-indent: -34px; font-size: 11px; line-height: 0; color: var(--color-text-secondary); border-bottom: 1px solid var(--color-border-default); }
.plot ol { position: absolute; inset: 0; display: flex; gap: 2px; justify-content: space-around; }
.plot li { flex: 1 1 0; max-width: 24px; } .plot li:hover { background: var(--color-bg-secondary); }
.plot a { display: flex; flex-direction: column; justify-content: flex-end; gap: 2px; height: 100%; } .plot a i:first-child { border-radius: 4px 4px 0 0; }
.ends, .legend { display: flex; justify-content: space-between; margin: 6px 0 0 34px; font-size: 12px; color: var(--color-text-secondary); }
.legend { flex-wrap: wrap; justify-content: flex-start; gap: 4px 20px; } .legend i { display: inline-block; width: 10px; height: 10px; margin-right: 6px; border-radius: 2px; }
.legend.inside { margin: -6px 16px 12px; }
#tip { position: fixed; z-index: 9; max-width: 320px; padding: 8px 12px; pointer-events: none; white-space: pre-line; font: 13px/1.5 var(--font-family, system-ui); color: var(--color-text-primary); background: var(--color-bg-primary); border: 1px solid var(--color-border-default); border-radius: 8px; box-shadow: 0 4px 16px #0004; }
@media (max-width: 1100px) {
  .menu button { display: block; } .menu nav:not(:popover-open) { display: none; }
  .menu nav:popover-open { position: fixed; inset: 72px 32px auto auto; flex-direction: column; padding: 12px; border: 1px solid var(--color-border-default); border-radius: 8px; background: var(--color-bg-primary); box-shadow: 0 4px 16px #0006; }
  .menu a { padding: 10px 16px; }
}
@media (max-width: 800px) {
  .top { gap: 8px; } .top img { height: 40px; } .top img:first-child { height: 44px; } .menu button { width: 44px; }
  .block, .split { grid-template-columns: 1fr; } .split { gap: 20px; } .ours { overflow-x: auto; } .now { gap: 12px 24px; }
}
</style>`;

/** `times` says when each run was, because Allure names a run only by its date, and a day has several. */
const namesOfRuns = (times: Map<number, number>) => `<script>{
  // When a new version of Allure writes the date in another way, the date comes back, and nothing breaks.
  const runs = ${JSON.stringify(Object.fromEntries(times))};
  const { get } = Object.getOwnPropertyDescriptor(Intl.DateTimeFormat.prototype, "format");
  Object.defineProperty(Intl.DateTimeFormat.prototype, "format", { get() {
    const format = get.call(this);
    return (time) => runs[time] ? "Run " + runs[time] + (this.resolvedOptions().hour ? ", " + format(time) : "") : format(time);
  } });
}</script>`;

const script = `<div id="tip" hidden></div>
<script>{
  const tip = document.getElementById("tip");
  document.addEventListener("pointermove", ({ target, clientX, clientY }) => {
    const says = target.closest?.("[data-tip]")?.dataset.tip;
    tip.hidden = !says;
    if (!says) return;
    tip.textContent = says;
    tip.style.left = Math.min(clientX + 14, innerWidth - tip.offsetWidth - 8) + "px";
    tip.style.top = Math.min(clientY + 14, innerHeight - tip.offsetHeight - 8) + "px";
  });
  // Allure explains the colors of this chart only under the mouse.
  const legend = '<div class="legend inside"><span><i style="background:var(--color-status-failed-bg)"></i>Real time</span><span><i style="background:var(--color-status-broken-bg)"></i>Extra time, one after another</span><span>Dotted line: how much faster</span></div>';
  new MutationObserver(() => {
    const title = [...document.querySelectorAll("#app *")].find((one) => !one.children.length && one.textContent === "Time of each run");
    const card = title?.closest('[class*="styles_widget"]');
    if (card && !card.querySelector(".legend")) card.insertAdjacentHTML("beforeend", legend);
  }).observe(document.getElementById("app"), { childList: true, subtree: true });
}</script>`;

interface Data {
  /** All runs, the oldest first. */
  runs: Run[];
  /** The lines of Allure's history, the newest last. */
  history: string[];
  features: Feature[];
  repo: string;
  /** The time of the newest run in the charts of Allure. In its history, it is another one. */
  newestTime: number;
}

export function dashboardPage(html: string, { runs, history, features, repo, newestTime }: Data): string {
  const recent = history.slice(-10).map(readHistory);
  const newest = recent.at(-1);
  const run = runs.find(({ number }) => number === newest?.run);
  if (!newest || !run) throw new Error("The newest run is not in the history of Allure.");
  const times = new Map([
    ...recent.map((one): [number, number] => [one.time, one.run]),
    [newestTime, newest.run],
  ]);
  const ours = [
    progress(features, newest),
    failing(recent, newest),
    problems(recent),
    slowest(recent, newest),
    allRuns(runs, new Set(recent.map((one) => one.run))),
  ];
  return makeOurs(html, "Andromeda Report", [
    [icon, `<link rel="icon" href="../icon.png">\n${namesOfRuns(times)}\n${style}`],
    [overview, '"overviewHref":""'],
    [/<div id="app">/, `${header(run, repo)}\n<div class="block">${ours.join("\n")}</div>\n<div id="app">`],
    [/<\/body>/, `${script}\n</body>`],
  ]);
}

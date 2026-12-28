---
title: Evidence stays out of git
type: decision
date: 2026-12-23
---

# Evidence stays out of git

- Each run gets its own Allure report, with both kinds of test in it.
- In the cloud, the newest reports are on a [public page](#the-public-page), with the numbers of all runs.
  The report and the evidence are also files of the run in GitHub Actions, for 7 days.
- Locally, everything goes into `reports/`, which git ignores.

Evidence in git would make the repo huge, and Linear [limits the size of files](../board.md#limits).
Reports are public, because the repo is. So tests use only test stores with made-up customers, and a report never shows a password or a PIN.

## See what a test does

Every test leaves a video, also when it passes, so a person can check the work of an agent without running anything.

1. Open the link in the comment "Open the report with the videos" of the pull request.
   GitHub changes this comment after every run of the pull request that made a report, and names the commit.
   A run that somebody started by hand has the link only at the top of its own page.
   You have to be signed in to GitHub. The comment also links to the [public page](#the-public-page), where nobody has to sign in.
2. Choose a platform and a case.
   "Overview" has the steps, and "Attachments" has the video and the pictures.

| Platform | The video shows |
| --- | --- |
| Web | The step of the test case at the bottom, and the mouse where it clicks. It starts after the sign-in, with a few seconds of loading |
| Android | The app from its home page on, after the activation. It plays at half speed, names the step at the top, and marks every tap with a red circle |

A video shows what a test does, but not that it can fail.
So the pull request also says how the test failed on purpose.

## What a failed web test leaves

| File in `reports/web/files/<case>` | What it shows | On GitHub too? |
| --- | --- | --- |
| `what-happened.txt` | The steps, and between them the messages of the app and the errors of the server and the browser. No addresses and no logins | Yes, and on the page of the run |
| `video.webm` | Everything after the sign-in | Yes |
| `test-failed-1.png` | The screen at the end | Yes |
| `error-context.md` | The text of the page at the end, for agents | Yes |
| `trace.zip` | Every click, server call and message of the browser | **Never**. It holds the login |

- **Start with the notes.** A message of the app is gone after about 6 seconds, but a check waits 30. So the screenshot often misses it.
- **When the sign-in fails**, the folder is `sign-in`, and its screenshot covers the fields. There is no video.
- **Only one run before is kept**, in `reports/web-before`. To run a failed case more than once, first copy its folder to another place in `reports/`.
- **On GitHub**, a run uploads the files only after a search found none of our secrets in them. The search cannot read pictures, so nothing may film or photograph a login.

## What a failed Android test leaves

| File in `reports/android/files/<case>` | What it shows | On GitHub too? |
| --- | --- | --- |
| `what-happened.txt` | The steps, with the time of each one, and the error | Yes, and on the page of the run |
| `video.mp4` | The app from its home page on | Yes |
| `test-finished.png` | The screen at the end | Yes |

When the app could not be activated, there is only the message of the app, because a picture would show the activation code.

## Commands

| Command | What it does |
| --- | --- |
| `mise run report` | Joins the newest results of all platforms in `reports/` to one report, `reports/report` |
| `mise run report:pages` | Builds the [public page](#build-it-on-your-computer) in `reports/pages/site`, without putting it online |
| `mise run evidence:download 14` | Gets the files of the last failed run of pull request 14 into `reports/github`. It also takes the number of a run |
| `mise run evidence:trace` | Reads the newest trace as text, for agents. Add `console` or `requests --failed` for more |
| `mise run evidence:show` | Opens the newest trace in a window. Needs Chrome or Edge on the computer |
| `mise run evidence:clean` | Shows how much space all evidence takes, in all worktrees, and moves it to the trash after a yes. The space is free when you empty the trash |

The skill [tests-investigate](../../.agents/skills/tests-investigate/SKILL.md) says how to get from these files to the reason.

Everything is in the one folder `reports/`, whichever tool made it. Tools suggest a folder each, such as `test-results`, `playwright-report` or `allure-results`, and then git, uploads and cleaning up need to know all of them.

## How the report looks

One run on GitHub makes one report for all platforms together.
Allure calls a platform an [environment](https://allurereport.org/docs/environments), and `apps/galaxy-access/allurerc.mjs` names them.
A case with the same name on three platforms shows up as one case with three results.
When one platform fails or cannot start, the report still appears with the others.

## The public page

Everyone can open <https://thuyen2908.github.io/andromeda/>, without signing in.
It works as soon as the owner has switched on [Pages](../setup/github.md#pages).

| Address | What it shows |
| --- | --- |
| `/` | The latest run, the numbers of all runs with charts, and the list of runs, newest first. It says when a platform did not run |
| `/runs/<number>/` | The report of one run, with the history of each case |

A second product gets its own list, such as `/<app>/`.

```mermaid
flowchart LR
  T["Tests, on a pull request"] -->|"results, for 7 days"| B["Publish reports, on main: build"]
  L["Branch test-runs: one line for each run"] --> B
  K["Files of older publish runs: the newest 30 reports"] --> B
  B --> P["Publish reports: publish"]
  P --> L
  P --> G["GitHub Pages"]
```

| What | How long | Where |
| --- | --- | --- |
| The numbers of a run: date, pull request, commit, and for each platform the cases and the time | Forever | `runs.jsonl`, the only file in the branch `test-runs` |
| Its report with the videos | The newest 30 runs, or fewer when they are over 800 MB together. Not longer than 90 days, because GitHub keeps no file longer | A file of the run of "Publish reports" that made it |

`packages/repo-setup/src/test-runs.ts` has these limits.
Reports never go into a branch, because every clone and every worktree would download them.

- **No run is lost.** Each publish adds all finished runs that are not in the list yet. So it does not matter when two finish together, or when a publish failed. When one fails, start a new "Publish reports" by hand, within 7 days. "Re-run jobs" does not work, because the list may have changed since then. After that, GitHub has removed the results, and the run is left out.
- **To make a report again**, for example after a fix in `allurerc.mjs`, remove the line of the run from `runs.jsonl` and start "Publish reports", also within 7 days.
- **A cancelled run is not on the page**, because a newer push replaced it. The list starts with run 45: before that, the way of filming still changed, and nobody checked those videos for a public page.
- **No code of a pull request can publish.** "Publish reports" runs the code of `main`. The job that reads the results may only read, and the job that publishes runs none of our code.
- **It searches again for our secrets**, also for an address of staging without its `https`. When it finds one, the report stays private, and the log of the run names the secret.
  It cannot read videos and pictures, so nothing may film a login.
- **Search engines** are asked not to list the page and the reports.

Every video shows the name, the street address and the phone number of the test store, because the app has them at the top.
They belong to our [test store](../../apps/galaxy-access/overview.md#test-environment), not to a real salon.
The owner said on 2026-12-29 that they may be public.

### Build it on your computer

`mise run report:pages` needs your key for the secrets, `gh` with a sign-in, and the list in `reports/records`:

```sh
git clone --branch test-runs --single-branch https://github.com/thuyen2908/andromeda.git reports/records
mise run report:pages
```

### When it gets too large

GitHub Pages allows [1 GB for a site and 100 GB of traffic a month](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits).
A report has about 9 MB today, with two cases on two platforms.
With all 388 cases, one run could have 1.6 GB.
Before that, move the reports to [Allure Report Storage](https://allurereport.org/docs/self-hosted-storage), a free service that runs on Cloudflare, with 10 GB of free storage.
It needs an account, a key, and probably a bank card.
The list of runs can stay as it is.

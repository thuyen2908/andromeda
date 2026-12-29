---
title: Evidence stays out of git
type: decision
date: 2026-12-23
---

# Evidence stays out of git

- Each run gets its own Allure report, with both kinds of test in it.
- Every full run on `main` puts its report on [a page of its own](#the-page-with-the-reports), with the numbers of all runs. A run of a pull request does not.
- The report and the evidence of every run are also files of the run in GitHub Actions, for 7 days.
- Locally, everything goes into `reports/`, which git ignores.

Evidence in git would make the repo huge, and Linear [limits the size of files](../board.md#limits).
The report of a pull request is a file in a public repo, so everyone who is signed in to GitHub can open it.
So tests use only test stores with made-up customers, and a report never shows a password or a PIN.

## See what a test does

Every test leaves a video, also when it passes, so a person can check the work of an agent without running anything.

1. Open the link in the comment "Open the report with the videos" of the pull request.
   GitHub changes this comment after every run of the pull request that made a report, and names the commit.
   A run that somebody started by hand has the link only at the top of its own page.
   You have to be signed in to GitHub.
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
| `trace.zip` | Every click, server call and message of the browser | **Never as it is**, because it holds a login. A full run leaves [a cleaned one](#the-trace-of-a-failed-web-case) for the report behind the login |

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

**A black box in a video or a picture hides a secret**, such as the keys of a PIN.
A step calls `app.cover()` with the place before the secret appears, and what that returns when it is gone, see `apps/galaxy-access/mobile/phone.ts`.
ffmpeg draws the boxes on the computer that runs the test.
When it cannot, there is no video, so nothing uncovered gets out.

## Commands

| Command | What it does |
| --- | --- |
| `mise run report` | Joins the newest results of all platforms in `reports/` to one report, `reports/report` |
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

The report of a pull request is one file with all videos inside, because one file is easy to open from GitHub.
The report of a full run has its videos in files of their own. With all cases, the browser would otherwise load hundreds of MB before it shows anything.

## The trace of a failed web case

In the report of a full run, a failed web case has the link **Open the trace**.
It shows every step with the page as it was, the calls to the server with their answers, and the messages of the browser.
The owner decided on 2026-12-29 that only failed web cases have one, to save space, and that comfort matters: hide only real secrets.
Android has no trace. There, the video and the steps are enough.

A trace holds much more than a video, so it goes a longer way:

1. **The tests clean it on the machine that made it.** `apps/galaxy-access/shared/trace.ts` hides our logins, every address of staging, PINs, everything that a test types, cookies, session keys, and fields such as `password`, `pin` and `token`.
2. **Then it searches the result for our secrets**, also in files that are no text. When one is left, or when it cannot read the trace, there is none, and the case says so in the report.
3. **The raw trace is deleted**, and the job encrypts the cleaned one. The repo is public, so everyone who is signed in to GitHub can download what a job leaves.
4. **The publisher puts it next to the report**, with the viewer of Playwright. So a trace opens on our own site, behind the login, and goes to no other website.

- **Left out:** the pictures between the steps, because nobody can search a picture, and the video shows the same. Also the code and the fonts of the app, so a page can have other letters. A trace of 38 MB becomes 3.5 MB.
- **A pull request has no trace.** Its report is not behind the login. Run the case on your own computer, and read the trace there with `mise run evidence:trace`.
- **A trace on your own computer stays as it is**, with all secrets. Never upload it.
- **A new kind of secret needs a new rule** and a test in `shared/trace.test.ts`. The search in step 2 finds only the values that we know.

## The page with the reports

Only people on a list can open it, with a code by email, see [the login](#the-login).

Somebody starts a [full run](where-tests-run.md#a-full-run-has-parts) by hand.
Runs at fixed times are not built yet.

| Address | What it shows |
| --- | --- |
| `/` | The [dashboard](#the-dashboard): how far we are, what fails, and how the runs did. Links lead to the newest report, to the list, and to GitHub, where a person starts a run. When the newest run left no report, it opens the list, so that old green charts never hide a broken run |
| `/runs/` | All full runs, newest first, with their numbers. It says when a platform left no results |
| `/runs/<number>/` | The Allure report of one full run, with every step and the videos. The newest 10 reports are there. **Back to overview** leads to the dashboard |

The owner chose a dashboard as the first page on 2026-12-29, see [what is on it](#the-dashboard).

A full run is a run of "Tests" on `main` that GitHub started at night or that somebody started by hand.
A run that somebody cancelled does not count.
A run where a platform took too long does.
When one part of a platform fails, the whole platform counts as failed, and its report still has the cases of the other parts.

```mermaid
flowchart LR
  T["Tests on main"] --> D
  subgraph W["Publish reports"]
    D["download: gets the numbers of all runs"] --> B["build: smaller videos, search for secrets, Allure"] --> P["publish: uploads, deletes old reports"]
  end
  P --> R["Bucket at Cloudflare"]
  R --> D
  R --> S["A small program shows the files"] --> A["Login: Cloudflare Access"]
```

| In the bucket | What it is | How long |
| --- | --- | --- |
| `records/<number>.json` | The numbers of a run: date, commit, the cases and the time of each platform, and whether it made a report | Forever |
| `runs/<number>/` | Its report, with the videos and the traces | The newest 10 reports. A run without a report takes no place |
| `trace/<version>/` | The viewer of Playwright for the traces, 1.7 MB | Forever, because older reports use it |
| `dashboard/` | The dashboard, 1.9 MB | Until the next run with a report |
| `runs/index.html`, `index.html`, and the pictures | The list, the first page, which opens the dashboard, the icon for the browser tab, and both logos | Until the next run |

All of it is in `packages/report-site`.

- **No run is lost.** Each publish adds all full runs that are not there yet. When one fails, start "Publish reports" by hand within 7 days. After that, GitHub has removed the results, and the run is left out.
- **It searches for our secrets before every upload**, also for an address of staging without its `https`. When it finds one, the report is not uploaded, and the log of the run names the secret. It cannot read videos and pictures, so nothing may film a login.
- **No package runs next to the key.** The key of Cloudflare can delete the numbers of all runs. So only the first and the last job get it, and they run nothing but `rclone` and our own script. It is in the GitHub environment `reports`, which works only on `main`. In `fnox.toml`, the tests of every pull request could open it.
- **Videos are MP4.** Playwright records WebM. The same video is about 8 times smaller as MP4, with 12 pictures a second. An Android video stays a small HTML page with an MP4 inside, because the page also draws the steps and the taps. When a video cannot be converted, it stays WebM.
- **Jobs hand over encrypted files.** The repo is public, so everyone who is signed in to GitHub can download what a job leaves. `seal.ts` encrypts the report for the key that GitHub has already.
- **A report asks no other website.** Allure puts Google Analytics into every report and has no option for it. `makeOurs` in `page.ts` takes it out, and lets a page load only from our own address. It stops when a new version of Allure has another page.
- **Allure takes the commit from git**, not from GitHub. Here that would be the newest one of `main`, so `build.ts` hides git from it and passes the commit of the tests.

Every video shows the name, the street address and the phone number of the test store, because the app has them at the top.
They belong to our [test store](../../apps/galaxy-access/overview.md#test-environment), not to a real salon.
The owner said on 2026-12-29 that they may be public.

### The dashboard

The upper part is ours, `packages/report-site/src/dashboard.ts`.
The lower part is the dashboard of Allure 3, set up in `apps/galaxy-access/allurerc.mjs`.
The owner chose both on 2026-12-29, after a trial page.

| Part | What it shows | Where the numbers come from |
| --- | --- | --- |
| Progress | How many cases of each feature are automated | The newest run, and [the totals](#the-totals-of-progress) |
| Failing the longest | The cases that fail, since when, and their last 10 runs | The history of Allure, from the newest 10 reports |
| Problems by platform | How often web and Android fail, and why | The same. `reasons` in `dashboard.ts` finds the reason in the message of the error. Add a line there when many land in "Another reason" |
| Slowest cases | The 8 slowest, and their usual time | The same |
| All runs so far | Passed and failed cases of every run, by month from 120 runs on | `records/`, which stays forever |
| The charts of Allure | The newest run, new failures and fixes, stability, and time | Allure. Its filter "Environment" counts only for these |

- **Why not only Allure:** its charts count, but name no case. Its "Problems by platform" shows which feature fails, not why. To use it, add `problemsDistribution` to `allurerc.mjs`.
- **The label `feature`** is what the charts of Allure group by. Playwright writes the first line of a spec, such as `Feature: Logs`, only into `subSuite`, so `build.ts` adds the label.
- **A run has its number, not only its date**, because a day has several. A script on the page puts it into the dates of Allure. When a new version of Allure writes them in another way, the date comes back, and nothing breaks.
- **Allure 3.34 makes no report when a case has a time such as 12.5 ms**, if a chart of the kind `durations` is there. Playwright writes whole milliseconds, so it never happened to us.

#### The totals of Progress

The owner adds cases in a Google Sheet that is not public.
Its tab "Counts" counts them by feature with a formula, and Google publishes only that tab, as text such as `APT,77`.
The publisher reads it before each dashboard.
The address is in the variable `CASE_COUNTS_ADDRESS` on GitHub.
When the sheet does not answer, or a feature is not in it, the column "Next free number" of the [features](../../apps/galaxy-access/overview.md#features) counts.
To publish the tab: **File, Share, Publish to web**, open "Published content and settings", and choose only "Counts" there too.
That second setting decides what goes public, and it starts with the whole sheet.
After the sheet is retired, delete the variable, and that table is the only source.

### The login

The owner decided on 2026-12-29 that the page is behind a login from the first day.
[Cloudflare Access](https://developers.cloudflare.com/workers/configuration/cloudflare-access/) shows a login page before every address, also the direct one of a video.
A person types an email address and gets a code.
Only an address in the rule group "People who can open the reports" gets one.
A login lasts one month, the longest that Cloudflare allows.

#### Who may open it

The list of people is in `fnox.toml`, one `REPORT_<NAME ON GITHUB>` for each, so a merged pull request is enough.
[Open the reports](../onboarding.md#open-the-reports) has the command.

When that file changes on `main`, the workflow "People who can open the reports" writes the whole list to Cloudflare.
Then it ends the login of everyone who is not in the list, because a login would go on for a month.

- **A mistake locks nobody out.** With an empty list, or a value that it cannot read, it stops before the first change.
- **A run that broke off is no problem.** Each one writes everything again. You can also start it by hand under "Actions".
- **Do not add a person in Cloudflare.** The next run takes them out again.

- **It stays shut when the login is off.** The program answers only when Access has checked the person. So a wrong click in Cloudflare hides the reports, and does not open them.
- **The bucket has no address of its own.** Only the program can read it.
- **The results of a full run are still on GitHub for 7 days**, with the videos, for everyone who is signed in there. "Tests" leaves them for "Publish reports". So a trace may not go there, also not a cleaned one, unless it is encrypted like the report.

### How large and how fast

Tried on 2026-12-29 on one computer, with 388 made-up cases on both platforms, copied from real results:

| What | Result |
| --- | --- |
| The report of one full run | 443 MB in 3,400 files. With real web videos, which were all the same here, about 540 MB. Ten of them fit into the free 10 GB |
| Opening it | 30 files, 2.7 MB, and no video or picture. It took less than a second from the same computer. Over the internet it depends on the connection |
| Opening a case | About 24 KB. A video loads when somebody opens it, about 0.3 MB |
| Making it | 10 seconds, and about 2 seconds of a processor for each web video |

### What it costs

R2, the storage of Cloudflare, is [free up to 10 GB](https://developers.cloudflare.com/r2/pricing/).
After that, each GB costs $0.015 a month.
Downloads are free.
The program that shows the files is free up to 100,000 requests a day, and the login for up to 50 people.

### What we did not take

| Instead of R2 | Why not |
| --- | --- |
| GitHub Pages | A site may have 1 GB, and cannot grow. Two full runs would fill it |
| [Allure Report Storage](https://allurereport.org/docs/self-hosted-storage), which also runs on Cloudflare | When it deletes a report, the numbers of that run are gone too. It exists only since July 2026 |
| ReportPortal | Needs a server of our own with a database, day and night |
| A paid service for reports | Costs money every month, and we would have to learn another report. Allure shows what we need |

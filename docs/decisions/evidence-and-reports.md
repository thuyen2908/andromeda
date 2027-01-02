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
| `trace.zip` | Every click, server call and message of the browser | **Never**, because it holds a login. No run on GitHub [makes one](#traces-stay-on-your-own-computer) |

- **Start with the notes.** A message of the app is gone after about 6 seconds, but a check waits 30. So the screenshot often misses it.
- **When the sign-in fails**, the folder is `sign-in`, and its screenshot covers the fields. There is no video.
- **Only one run before is kept**, in `reports/web-before`. To run a failed case more than once, first copy its folder to another place in `reports/`.
- **On GitHub**, a run uploads the files only after a search found none of our secrets in them. The search cannot read pictures, so nothing may film or photograph a login.

## The message of the app is in the error

A check says only what is missing, such as "ENTER PASSWORD is not visible".
The app often says why, but only for some seconds: about 6 on the web and 4 on Android.
So an error begins with the last message of the app, such as "The app says: Technician not found or not have permission".

- **Only from the last two steps.** An older message has nothing to do with the failure.
- **It can also be a message that is no error**, such as that something was saved. So read the rest of the error too.
- **On the web**, the page itself reports each message, see `web/watch.ts`.
- **On Android**, nothing reports them, and its log does not have them either. So a wait looks at the screen every 2.5 seconds, see `mobile/phone.ts`. A message is a box that touches the top of the screen in the middle. Passing cases did not get slower on 2027-01-02: LOG-1 took 32 seconds, and 34 before.

## What a failed Android test leaves

| File in `reports/android/files/<case>` | What it shows | On GitHub too? |
| --- | --- | --- |
| `what-happened.txt` | The steps, with the time of each one, the messages of the app, and the error | Yes, and on the page of the run |
| `video.mp4` | The app from its home page on | Yes |
| `test-finished.png` | The screen at the end | Yes |

**The technicians did not load?** The home page then stays without them, and the app shows no message.
The error says whether the app has them in its database.
With them, it is probably a bug of the app.
Without them, the server or the loading is the reason.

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

## Traces stay on your own computer

A trace holds the login, addresses of staging, and the PINs that the app gets from its server.
Everyone who is signed in to GitHub can open the files of a run, and no search can promise that it finds all of that.
So only a web case that fails on your own computer leaves a trace, and nobody uploads it.

When a web case fails on GitHub, look at its notes, video, screenshot and page text first.
When these are not enough, run the case on your own computer, and read the trace there with `mise run evidence:trace`.

## The page with the reports

It is at <https://andromeda-reports.thylia.workers.dev>, with [one login for everyone](#one-login-for-everyone).

Somebody starts a [full run](where-tests-run.md#a-full-run-has-parts) by hand.
Runs at fixed times are not built yet.

| Address | What it shows |
| --- | --- |
| `/` | The [dashboard](#the-dashboard): how far we are, what fails, and how the runs did. Links lead to the newest report, to the list, and to GitHub, where a person starts a run. When the newest run left no report, it opens the list, so that old green charts never hide a broken run |
| `/runs/` | All full runs, newest first, with their numbers. It says when a platform left no results |
| `/runs/<number>/` | The Allure report of one full run, with every step and the videos. The newest 10 reports are there. **Back to overview** leads to the dashboard |

The owner chose a dashboard as the first page on 2026-12-29, see [what is on it](#the-dashboard).

A full run is a run of "Tests" on `main` that somebody started by hand.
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
  R --> S["A small program asks for the login and shows the files"]
```

| In the bucket | What it is | How long |
| --- | --- | --- |
| `records/<number>.json` | The numbers of a run: date, commit, the cases and the time of each platform, and whether it made a report | Forever |
| `runs/<number>/` | Its report, with the videos | The newest 10 reports. A run without a report takes no place |
| `dashboard/` | The dashboard, 1.9 MB | Until the next run with a report |
| `runs/index.html`, `index.html`, and the pictures | The list, the first page, which opens the dashboard, the icon for the browser tab, and both logos | Until the next run |

All of it is in `packages/report-site`.

- **No run is lost.** Each publish adds all full runs that are not there yet. When one fails, start "Publish reports" by hand within 7 days. After that, GitHub has removed the results, and the run is left out.
- **It searches for our secrets before every upload**: the logins, the key for the AI model, and every address under the domains of staging. When it finds one, the report is not uploaded, and the log of the run names the secret. It cannot read videos and pictures, so nothing may film a login.
- **No package runs next to the key.** The key of Cloudflare can delete the numbers of all runs. So only the first and the last job get it, and they run nothing but `rclone` and our own script. It is in the GitHub environment `reports`, which works only on `main`. In `fnox.toml`, the tests of every pull request could open it.
- **Videos are MP4.** Playwright records WebM. The same video is about 8 times smaller as MP4, with 12 pictures a second. An Android video stays a small HTML page with an MP4 inside, because the page also draws the steps and the taps. When a video cannot be converted, it stays WebM.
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
| Problems by platform | How often web and Android fail, and why | The same, see [the reasons](#the-reasons-of-failures). The mouse shows the three errors that come most often |
| Slowest cases | The 8 slowest, and their usual time | The same |
| All runs so far | Passed and failed cases of every run, by month from 120 runs on | `records/`, which stays forever |
| The charts of Allure | The newest run, new failures and fixes, stability, and time | Allure. Its filter "Environment" counts only for these |

- **Why not only Allure:** its charts count, but name no case. Its "Problems by platform" shows which feature fails, not why. To use it, add `problemsDistribution` to `allurerc.mjs`.
- **The label `feature`** is what the charts of Allure group by. Playwright writes the first line of a spec, such as `Feature: Logs`, only into `subSuite`, so `build.ts` adds the label.
- **A run has its number, not only its date**, because a day has several. A script on the page puts it into the dates of Allure. When a new version of Allure writes them in another way, the date comes back, and nothing breaks.
- **Allure 3.34 makes no report when a case has a time such as 12.5 ms**, if a chart of the kind `durations` is there. Playwright writes whole milliseconds, so it never happened to us.

#### The reasons of failures

`reasons` in `packages/report-site/src/dashboard.ts` has the groups, and the first one that fits the error counts.
"The app showed an error" comes before the groups about a missing text, because the message of the app says more.

**When the same error comes in three of the newest 10 runs under "Another reason"**, "Publish reports" creates a ticket in Backlog, with the error and links to the reports.
Two errors are the same when only numbers or names in quotes differ.
While that ticket is open, it creates no second one.
After it is closed, only new failures count.
It creates 3 tickets at most each time.

Then a person or an agent finds out why the error comes, and repairs it or adds a line to `reasons` in a pull request.
No AI makes or renames groups by itself: they would change from week to week, and nobody could compare the runs.

#### The totals of Progress

The totals are the numbers in `specs/`, with the [placeholders](../writing-tests.md#a-case-that-nobody-has-automated-yet) of cases that nobody has automated yet.
A case with `@blocked` or `@skip` does not count, because nobody can work on it or trust it now. The owner decided it on 2027-01-02.
A journey counts as automated only when all its parts run.
One that still has a comment "Not automated yet" in `specs/` counts separately, as "1 more in part".

### One login for everyone

The owner decided on 2026-12-31 that everyone uses the same username and password.
A list of people with a code by email was annoying, for the readers and for the owner.

The username is `andromeda`.
The password is the secret `REPORTS_PASSWORD` in `fnox.toml`.
Print it in your own terminal, and not through an agent:

```sh
fnox get REPORTS_PASSWORD
```

A login lasts one week, and ends early when the password changes.
Someone without a key for our secrets gets the password from the owner, in a private chat.

- **To change the password**, for example when somebody leaves, run `fnox set REPORTS_PASSWORD` and merge that. It needs at least 16 characters. Then the owner pulls `main` and runs `mise run report:setup`, see [Cloudflare](../setup/services.md#cloudflare). Until then, the old one works.
- **Nothing secret may be in a report**, because many people know the password. So [traces stay out](#traces-stay-on-your-own-computer), and the search for our secrets comes before every upload.
- **The login page is our own**, `login.ts` in `packages/report-site`. The small window of the browser needs no code, but it asks again after every restart, and password managers often cannot fill it in. Only the icon and the logo load without a login.
- **It only shows files.** Nobody can change one or get a list of them, and the bucket has no address of its own.
- **The results of a full run are also on GitHub for 7 days**, with the videos, for everyone who is signed in there.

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
The program that shows the files is [free up to 100,000 requests a day](https://developers.cloudflare.com/workers/platform/limits/).
After that, it answers with an error until the next day, so many visitors cost us nothing.

### What we did not take

| Instead of R2 | Why not |
| --- | --- |
| GitHub Pages | A site may have 1 GB, and cannot grow. Two full runs would fill it |
| [Allure Report Storage](https://allurereport.org/docs/self-hosted-storage), which also runs on Cloudflare | When it deletes a report, the numbers of that run are gone too. It exists only since July 2026 |
| ReportPortal | Needs a server of our own with a database, day and night |
| A paid service for reports | Costs money every month, and we would have to learn another report. Allure shows what we need |

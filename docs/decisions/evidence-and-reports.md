---
title: Evidence stays out of git
type: decision
date: 2026-12-23
---

# Evidence stays out of git

- Each run gets its own Allure report, with both kinds of test in it.
- In the cloud, reports go to GitHub Pages. Videos and traces are kept with the run in GitHub Actions, for 90 days at most.
- Locally, everything goes into `reports/`, which git ignores.

Evidence in git would make the repo huge, and Linear [limits the size of files](../board.md#limits).
Reports are public, because the repo is. So tests use only test stores with made-up customers, and a report never shows a password or a PIN.

## How the report will look

Not built yet.

One run makes one report, for all platforms together.
Allure calls a platform an [environment](https://allurereport.org/docs/environments), so a reader can look at everything, or choose only Web, Android or Windows.
A case with the same name on three platforms shows up as one case with three results.

```mermaid
flowchart LR
  W["Web tests, Linux"] --> J["Last job: joins the results"]
  A["Android tests, Linux"] --> J
  X["Windows tests, Windows"] --> J
  J --> P["GitHub Pages"]
```

| Address on GitHub Pages | What it shows |
| --- | --- |
| `/` | The list of runs, newest first, with the result of each platform |
| `/runs/<number>/` | The report of one run |

- When one platform fails or cannot start, the report still appears with the others, and says what is missing.
- A second product gets its own list, such as `/<app>/`.
- A site on GitHub Pages has a size limit, so old runs are removed.

---
title: Writing pages
type: guide
---

# Writing pages

People and agents both read these pages, and agents write many of them.

- **One topic per page:** one feature, one business rule, one decision.
- **Start with a header** that has `title` and `type`, on every page under `docs/` and `apps/`. Decisions also have a `date`.
- **Put it where it belongs:**

| Type | Folder |
| --- | --- |
| `guide` | `docs/` |
| `decision` | `docs/decisions/` |
| `app` | `apps/<app>/overview.md` |
| `feature` | `apps/<app>/features/<name>.md` |
| `rule` | `apps/<app>/rules/<name>.md` |

- **Link with the real path**, relative to the page and with `.md`, such as `../rules/refund-limit.md`. `mise run check` finds broken links.
- **Images and GIFs go into `docs/assets/`**, with a text for people who cannot see them. Keep each under 1 MB, because git keeps every old version. Screenshots and videos of test runs do not belong there, see [evidence](decisions/evidence-and-reports.md).
- **A fact lives on one page.** Other pages link to it.
- **Outside lists and tables, put each sentence on its own line**, so a review can comment on it.
- **Say only what is true now.** Mark what is planned as "not built yet".

## Business rules

A rule page says where the rule comes from:

| Source | Example | May a test rely on it? |
| --- | --- | --- |
| documented | A page of the app's docs, with the link | Yes |
| source code | A file of the app at the pinned version | Yes |
| person | Someone confirmed it, with name and date | Yes |
| observed | We saw the app do it | Only after a person confirms it |

The last row matters.
Without it, a bug we once saw becomes the expected result.

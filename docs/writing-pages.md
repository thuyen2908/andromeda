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
| `app` | `apps/<app>/overview.md`, and long lists to look things up next to it, such as `settings.md` |
| `feature` | `apps/<app>/features/<name>.md` |
| `rule` | `apps/<app>/rules/<name>.md` |

- **Link with the real path**, relative to the page and with `.md`, such as `../rules/refund-limit.md`. `mise run check` finds broken links.
- **Images and GIFs go into `docs/assets/`**, with a text for people who cannot see them. Keep each under 1 MB, because git keeps every old version. Screenshots and videos of test runs do not belong there, see [evidence](decisions/evidence-and-reports.md).
- **A fact lives on one page.** Other pages link to it.
- **Outside lists and tables, put each sentence on its own line**, so a review can comment on it.
- **Say only what is true now.** Mark what is planned as "not built yet".

## Our voice

Clear first, then warm.
Many readers are not native speakers, so use short sentences and everyday words, also when a text is meant to be fun.

| Text | How it sounds |
| --- | --- |
| README, descriptions on GitHub, news for the team | Warm and a little playful. One or two emoji in a text |
| Pages, tickets, pull requests | Calm and direct. No jokes |

Warmth comes from real things, not from big words:

- **Show something from the app.** A person can picture "from a salon's first appointment to the last receipt", and nobody can picture "comprehensive test coverage".
- **Talk to the reader**, and say what they can do now.
- **Be honest.** Say what does not work yet, in the same friendly tone.
- **One surprising detail is enough.** Leave it out when someone would need a dictionary for it.

| Flat | Ours |
| --- | --- |
| The home of end-to-end tests for all XSofts products | End-to-end tests for every XSofts product, from a salon's first appointment to the last receipt |
| This tool facilitates the management of application files | `mise run app:download` gets you the app version that we test |

Agents use the skill `humanizer` on every README, description or new page before they show it, with this part as the sample of our voice.
When the skill and this page disagree, this page wins.

## What you learn while working

Agents forget everything at the end of a session, and a memory of one tool stays on one computer.
So what the next person or agent should know goes into the repo, also when nobody asked for it, and also when a QA only mentioned it in a chat.

| You learned | Where it goes |
| --- | --- |
| How the app, the portal or a test store behaves | `apps/<app>/overview.md`, or the page of the feature. Say how you know it, see [business rules](#business-rules) |
| A trap of the app that every test has to avoid | Into the code of the shared step, and one line on the page |
| Something that looks like a bug | The page of the feature, under "Probably bugs", with how sure you are. Tell the person too |
| A fact about a tool or this repo | The page or the decision about it |
| How agents should work from now on | Not into this pull request. It is a rule, so follow [writing rules](writing-rules.md) |

Every pull request says under "What we learned" what it was, or "Nothing new".

## Business rules

A rule page says where the rule comes from:

| Source | Example | May a test rely on it? |
| --- | --- | --- |
| documented | A page of the app's docs, with the link | Yes |
| source code | A file of the app at the pinned version | Yes |
| person | Someone confirmed it, with name and date | Yes |
| developer's list | A developer read it in the code of the production version, in a [list that is not public](../apps/galaxy-access/settings.md#where-this-comes-from) | Only after somebody tried it on staging, or a person confirms it |
| observed | We saw the app do it | Only after a person confirms it |

The last two rows matter.
Without them, a bug that we once saw or read becomes the expected result.

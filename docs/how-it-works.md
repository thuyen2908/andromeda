---
title: How it works
type: guide
---

# How it works

The whole repo on one page, for a person or an agent that sees it for the first time.
Each part links to the page that knows more.

## In one sentence

A test case is a short text in plain English, code does its steps on the web and on Android, GitHub runs them, and a page shows what works.
Some cases have no code: [AI does their steps](decisions/ai-tests.md), and only on a computer or in Devin.

## From an idea to the dashboard

```mermaid
flowchart TD
  I["Idea or case from the list"] --> T["Ticket on Linear"]
  T --> S["Scenario in apps/galaxy-access/specs"]
  S --> W["Steps for the web: Playwright"]
  S --> A["Steps for Android: Playwright starts Maestro"]
  W --> P["Pull request: checks, all tests, AI reviews"]
  A --> P
  P -->|"A person says yes"| M["main"]
  M -->|"Somebody starts it"| F["Full run on GitHub, in parts"]
  F --> D["Reports and dashboard on Cloudflare, behind a login"]
```

## The parts

| Part | What it does | More |
| --- | --- | --- |
| `apps/galaxy-access/specs` | The cases, one file for each feature. One text for all platforms | [Writing tests](writing-tests.md) |
| `apps/galaxy-access/web`, `mobile` | The code for the steps of a platform | [One spec for all platforms](decisions/one-spec-for-all-platforms.md) |
| `apps/galaxy-access/shared` | The test store, the portal, PINs, the time zone | [Test data in the portal](decisions/test-data-in-the-portal.md) |
| `apps/galaxy-access/ai` | Lets AI do the steps of a case that has no code yet | [AI tests](decisions/ai-tests.md) |
| `apps/galaxy-access/*.md`, `features`, `rules` | What the app does, and how we know it | [Galaxy Access](../apps/galaxy-access/overview.md) |
| `packages/app-files` | Gets the `.apk` that we test | [App files](app-files.md) |
| `packages/report-site` | Builds the reports and the dashboard, and says who may open them | [Evidence and reports](decisions/evidence-and-reports.md) |
| `packages/repo-setup` | Set-up of a checkout, reviews, small checks | [Tools](tools.md) |
| `.agents/skills` | Instructions for agents, for work that comes again and again | [Writing rules](writing-rules.md) |
| `fnox.toml` | Our secrets, encrypted | [Encrypted secrets](decisions/encrypted-secrets.md) |
| `mise.toml` | Every tool with its version, and every command | `mise run` lists the commands |

The main tools: mise for every tool and command, TypeScript with Node, Playwright and Maestro for the tests, Allure for the reports, fnox for the secrets, GitHub Actions to run it all, Linear for tickets, CodeRabbit and Kodus for reviews.
Playwright cannot drive an app on a phone, so Maestro does that part.
[Tools](tools.md) has all of them, with the reason for each.

## Who does what

- **People** decide: what gets tested, what is merged, who gets access, what money is spent.
- **Agents** do the work of a ticket, up to a pull request: Claude Code on a computer or in the cloud, and Devin. See [from idea to done](workflow.md).
- **Tools** check every pull request with our own checks. When it is ready, it also gets [AI reviews](pull-requests.md#ask-for-a-review).
  The tests on staging run too when the code of the tests changed, but not for a copy of the repo, because GitHub gives it no secrets.

## Why it is like this

Each choice has a page with its reason, see [decisions](decisions/index.md).
What we looked at and did not take is in [tools we left out](decisions/tools-we-left-out.md).

## Good questions to ask an agent here

- "What happens when I run `mise run test:web`?"
- "Why do we use Gherkin?"
- "Which cases do we have for appointments, and which are missing?"
- "How do I add a test for refunds?"
- "Who can read our secrets?"

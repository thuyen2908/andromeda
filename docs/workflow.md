---
title: From idea to done
type: guide
---

# From idea to done

```mermaid
flowchart TD
  A["Idea: talk it through with Devin or Claude Code, or write a ticket by hand"] --> R{"Ready?"}
  R -->|"Yes"| B["Todo"]
  R -->|"Not yet"| L["Backlog"]
  L -->|"A person claims it, and answers the open questions"| B
  B --> C{"Who does it?"}
  C -->|"Devin, started by a label"| D["Cloud: Devin runs tickets-claim"]
  C -->|"A person"| E["Local: that person runs tickets-claim"]
  D --> F["Pull request, ticket in In Review"]
  E --> F
  F --> G["A person decides, and an agent may merge"]
  G --> H["Ticket moves to Done"]
```

Devin and Claude can both finish a ticket, see [work in the cloud](setup/cloud.md) for what each can do.
How to reach the board, and when a ticket is ready, is in [board](board.md).

## Labels

A ticket has exactly one label for its kind of work, and its pull request has the same one.
The names are equal in Linear and on GitHub.

| Label | The work |
| --- | --- |
| `tc:ai-test` | Write a test case that AI runs, only when a person asked for AI, or let AI run existing cases on a [new platform](../.agents/skills/tickets-new/SKILL.md#support-a-new-platform). It does not mean a test of an AI |
| `tc:coded-test` | Write a coded test, which is the normal way, or the code for a case that AI runs |
| `repo:setup` | Tools, scripts, GitHub, clouds and secrets |
| `repo:docs` | Pages, and the skills and rules for agents |
| `repo:dependencies` | Updates of libraries and tools. Only on GitHub, and Renovate sets it by itself |

**Three more start Devin:** `devin:lite`, `devin:normal` and `devin:fusion`, each with [the agent of its name](#which-agent-in-devin).
They are only in Linear, and a ticket can have one of them next to the label for its work.
Add one only when Devin should start at once, and not when you create a ticket for later.

## Rules

- **The assignee is a person, and answers for the ticket.** Claiming a ticket assigns the person that the agent works for. When Devin does the work, the ticket also has the [label](#which-agent-in-devin) that started it.
- **Only ready tickets are built.** Claiming one from Backlog starts a talk to make it ready, not the work.
- **A claimed ticket is not free.** Ask before taking it over.
- **One ticket, one worktree, one branch, one pull request.** Do several tickets one after another.
- **The pull request explains itself.** See [pull requests](pull-requests.md) for the title and the description.
- **A person decides what is merged, and an agent may do it.** See [merge](pull-requests.md#merge). The merge moves the ticket to Done.
- **Columns only show progress.** Moving a card by hand starts nothing. When a card and its pull request disagree, the pull request is right, so fix the card.

## What an agent may do

This repo is made for agents, so they run the workflow themselves. Asking for small things costs a person more time than fixing a small mistake.

| An agent does it without asking | Only after a yes |
| --- | --- |
| Branches, worktrees, commits and pushes, but not to `main` | Merging, see [merge](pull-requests.md#merge) |
| Opening, changing, closing and reopening its own pull requests, asking for reviews, answering them | Closing the work of someone else |
| Creating, changing, moving and closing tickets | Creating more than one ticket: first the list, then the tickets |
| Starting, repeating and cancelling runs on GitHub | Deleting releases, secrets or branches of others, and the settings of GitHub, Linear or Devin |
| Adding and updating packages and tools, with the [rules for them](writing-code.md) | Spending money, except the AI of a test that the ticket asks for |
| Browsers, emulators that it started, and tests on staging with our test stores | Using or closing an emulator that it did not start, because another run or a person can be using it. Anything on production, or that reaches a real salon |
| Moving files that it made to the trash | Deleting anything that it did not make |

One yes lasts for the whole task or [night](../.agents/skills/night-run/SKILL.md) that it was given for.
Signing in, paying, and creating keys stay with a person, always.
Afterwards the agent says what it did, with the links.

## Which agent in Devin

Devin has several agents, and the choice decides most of the cost.
The line "Preferred model to implement" in a ticket [names the one that fits](../.agents/skills/tickets-new/SKILL.md#the-last-lines), such as "in Devin Normal".
Devin cannot choose it by itself, because the agent is set before it reads the ticket.
So **add the label of that agent to the ticket in Linear**, or ask an agent to add it.
Devin starts within seconds.

| The ticket | Agent | Label |
| --- | --- | --- |
| A small change that is described completely, such as a docs fix | **Lite** | `devin:lite` |
| For a smaller model, such as most of `tc:coded-test` | **Normal** | `devin:normal` |
| Not for a smaller model | **Fusion**, from the start. The first ticket ran on it, and used 14% of the weekly quota or more | `devin:fusion` |

- **Do not assign the ticket to Devin as well.** Assigning it starts Devin too, and then [two sessions do the same work](setup/devin.md#two-sessions-for-one-ticket). This also counts for Devin itself.
- **Lite or Normal stopped or is stuck?** A person switches to **Fusion** in the same session. A new label would start a second one.
- **Fusion tried twice and is stuck?** A person switches to **Claude Opus 5.6** in the same session, as long as Devin has it.
- **To start the same ticket again**, take the label off and add it again. First look whether a pull request or a session is still open.

Findings of a [review](pull-requests.md#ask-for-a-review) stay in the same session, because it knows the ticket.
When that session runs on Lite and a finding is about code, switch it to Normal first.

Do not use Ultra, because it uses up the quota fastest.
Whoever suggests a ticket for Devin also names the agent.

## Helpers and parallel sessions

An agent can give a part of its work to a subagent, or start another session in a worktree of its own.
**Choose the model and the thinking effort for each one, and name both when you start it.**
Without that, most tools give the helper the same model and effort as the main agent, so a search through files costs as much as a hard decision.
This counts for every tool, such as Claude Code, Codex, Orca or Paseo, and for models of every maker.

Take the smallest one that is good enough, not the newest one:

| The work | Level | Effort | On 2026-12-30, for example |
| --- | --- | --- | --- |
| Search, count, sort, read logs, change the same thing in many files | Small | Low to medium. A small model often needs high | Claude Haiku, GPT Luna |
| A clear task with a check that shows a mistake: a test like an existing one, a page from given sources, reading many pictures | Middle | Medium to high | Claude Sonnet, GPT Sol |
| Open choices, a new design, secrets, what agents may do, the last check before a merge | Strong | Medium to high | Claude Opus, GPT Astra |

- **Names get old.** When you do not know which models your tool has, look at its list. The level counts, not the name.
- **Raise one thing at a time.** When a helper fails, first make the task clearer, then raise the effort, then the model. The highest effort is only for a problem that did not work twice.
- **Think of the whole price.** A helper starts without knowing anything, so a small question is cheaper when you answer it yourself. Several at once use up the same limit faster.
- **Give it the content, not a hint:** the task, the files, what done looks like, and what it may not touch. Two that write never get the same files.
- **Its answer is a claim.** Check the important parts yourself before you use them, and before you tell the person.
- **Your tool cannot choose?** Say so, and do the work yourself or ask the person to pick the model.
- **Say what you chose** in the name of the helper, such as "[sonnet] Write the settings page". Then the person sees where the money goes.

| Tool | Where to choose |
| --- | --- |
| Claude Code | `model` and `effort` when it starts a subagent or a session, or in the file of the subagent |
| Codex | In the request, or `[agents]` in `config.toml`, or `model` and `model_reasoning_effort` in the file of the agent |
| Paseo | `--model` and `--thinking` of `paseo run` |
| Others | The choice of the model when the session starts |

A person decides whether a new session starts at all, unless they asked for one.
For Devin, see [above](#which-agent-in-devin).
For a ticket, the line "Preferred model to implement" says the level.

## Worktrees

A worktree is a second folder of the same repo, with its own branch.
Several tickets can be open at once, and the main checkout stays on a clean `main`.

The agent starts one without asking, unless the person wants something else:

1. **Already in a worktree, with no other work in it?** Use it. `git worktree list` shows them, with the main checkout first.
2. **Does your tool make worktrees?** Use its own way, such as `EnterWorktree` in Claude Code, so that the tool shows the worktree and can clean it up. If only the person can do that, ask them to, and stop there.
3. **Otherwise** run `git fetch`, then `git worktree add ../<repo>-worktrees/<branch> -b <branch> origin/main`, and work in that folder.

Some tools choose the branch name themselves.
If the ticket ID is not in it, rename the branch with `git branch -m <name>` before the first push.

A git hook runs `mise run setup` in a new worktree and after a pull, so no tool needs its own setup script.
It does so only when the code is already in `main` on GitHub.
For a branch with other commits, or with changes that are not committed, run `mise run setup` yourself.

> [!WARNING]
> Setup and checks run code from the branch.
> Read the changes of a person you do not know on GitHub first, before you run or commit anything on their branch.

Files that git ignores are not copied. On macOS the `builds` folders with app files are links to the main checkout. On Windows, run `mise run app:download` when you need them.

After the merge, remove the worktree in the tool that made it, or with `git worktree remove <folder>`.

Devin needs none of this, because every session has its own computer.
The [decision](decisions/worktrees.md) has the reason.

## Temporary files

Agents put every temporary file into `.scratch/`, in the top folder of the worktree they work in.
Not into `/tmp`, the home folder or the repo itself, and also not into another folder that their own rules or skills name, such as `.worktrees/`.
Git ignores `.scratch/`, and it disappears with the worktree.

| Place in `.scratch/` | What goes there |
| --- | --- |
| `handoff.md` | Where the work stands: the goal, what is done, the next step, open questions. Rewrite it before you stop |
| `progress.md` | One dated entry per step or decision. Only add, never change old ones |
| `plans/` | Plans and drafts, also the text of a pull request |
| `evidence/` | Screenshots, videos and logs that show a result |
| `tmp/` | Everything else: downloads, scripts and output that you need once. Empty it when the ticket is done |

- When `handoff.md` exists at the start of a session, read it first.
- A script in `.scratch/tmp/` does not find the packages of an app by their name. Import them by their path, such as `../../apps/galaxy-access/node_modules/@playwright/test/index.mjs`.
- Create a folder when you need it, and give files a name that says what they are.
- What others need goes into a page, the ticket or the pull request, because nobody else sees `.scratch/`.
- A saved sign-in of a browser is a secret. Remove it when you are done.
- App files go into `apps/galaxy-access/builds`, and test reports into `reports/`.

## From AI to code

A [test case](writing-tests.md) is a scenario in Gherkin.
A new one gets code, which is free to run.
When a person asks for it, AI does the steps instead. That is quicker to finish, but costs a little on every run.

An AI test can get code later:

1. A `tc:ai-test` ticket adds the scenario, with tags such as `@android-ai`.
2. The tag says that the code is missing. Nobody creates a ticket for later, because it would wait on the [board](board.md#limits) for months.
3. The agent that finishes a `tc:ai-test` ticket says how many cases still run with AI. From ten on, it offers to suggest which ones should get code. A person can also ask for that at any time.
4. The agent suggests up to five cases with the skill `tickets-new`. A person chooses, and only those get a `tc:coded-test` ticket.
5. That ticket adds the code for the phrases of the case, and changes the tag to `@android`. The text stays the same.

To see all cases that still run with AI:

```sh
git grep -nE -A1 "@(web|android|windows|ios)-ai" -- "*.feature"
```

[AI runs a case only when someone asks](decisions/ai-tests.md) has the reason.

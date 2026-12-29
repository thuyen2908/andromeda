---
title: thylia-bot
type: guide
---

# thylia-bot

`thylia-bot` is the assistant of this repo on GitHub.
Tag it in a pull request, and it answers, fixes something small, or reviews the change.
It is a normal GitHub account of the owner, and the AI behind it is Claude.

It works since 2026-12-29, see [the first test](https://github.com/thuyen2908/andromeda/pull/76).
Why it is built like this is in [the decision](decisions/thylia-bot.md).

## Ask it

Write a comment in the **conversation** of a pull request:

> @thylia-bot the link in docs/tools.md to the decision about Kodus is broken. Can you fix it?

- 👀 on your comment means that it started. An answer comes for every start, also when something went wrong.
- Name the file, or quote the finding that you mean.
- **A comment at a line of code does not start it.** Neither does changing an old comment. Write a new one in the conversation.
- It works on the newest commit at that moment. When someone pushes while it works, it commits nothing and says so. Tag it again.

No 👀 after two minutes? It starts only when all of this is true:

- You have write access to the repo. For everyone else, nothing starts.
- The pull request is open, and its branch is in this repo, not in a copy.
- A person wrote the comment. Comments of apps and of the bot itself start nothing.

## What it can do

| You ask for | You get |
| --- | --- |
| An answer | A comment that names the files it looked at |
| A small fix | A Verified commit on the branch, and a comment. The checks and tests then run as after every push |
| A file deleted, moved or renamed | A comment. It can only change files and add new ones |
| A big change, or a decision | A comment that says what a person has to decide |
| A review | A comment with the findings and the risk. It never presses **Approve** or **Request changes** |
| Something it thinks is wrong | A no, with the reason |

It cannot merge, and it cannot run anything.
So it does not know whether its fix works before the checks have run.

It may change only files in `apps/`, `docs/` and `packages/`.
Not in there: `packages/repo-setup/`, every `package.json`, `AGENTS.md`, `CLAUDE.md`, `.toml` and hidden file.
With one of these in its change, it commits nothing, and says which file needs a person.
The exact list is `mayChange` in `packages/repo-setup/src/thylia-bot.ts`.

## What it costs

It costs no money.
Each start uses a part of the Claude plan of the owner, also when someone else asks.
The first answer took about a minute.
With an API key, each of the first three would have cost 7 to 11 cents.
A review of a big change costs more.
How much of the plan that is, Claude does not say.
When the plan is used up, the bot says that it could not finish.
A start stops by itself after 20 minutes, and GitHub is free for public repos.

It uses Opus, with the version that the action knows.
To use less of the plan, write `--model sonnet` in `.github/workflows/thylia-bot.yml`.

## Stop it

Each of these is enough:

| What | How |
| --- | --- |
| Stop one answer | **Actions, thylia-bot**, the run, **Cancel workflow** |
| Switch it off, and on again later | `gh workflow disable thylia-bot.yml`, and `gh workflow enable thylia-bot.yml` |
| Take its access to GitHub back, for good | As the bot: **Settings, Developer settings, Personal access tokens, Tokens (classic)**, then **Delete** |
| Take its access to Claude back, for good | On claude.ai: **Settings, Claude Code, Authorization tokens** |

Deleting a secret on GitHub is not enough, because the key behind it still works.
Some people report that a deleted token of Claude [went on working](https://github.com/anthropics/claude-code/issues/57400), so try the bot once afterwards.

## Agents on a computer

On the computer of the owner, `thylia-bot` also speaks for the local agents.
Everyone then sees what came from the owner, and what from an agent:

| What | Account |
| --- | --- |
| Pull requests, commits, pushes and merges | The owner |
| Comments, answers to findings, requests for a review | `thylia-bot` |

`mise run review:ask` and `mise run review:close` do that by themselves.
They look for the login of the bot in `.config/gh-thylia-bot` in the home folder, and use the normal account when there is none.
So for everyone else, and for Devin, nothing changes.

For any other comment, an agent uses the same login:

```sh
mise exec -- env GH_CONFIG_DIR=$HOME/.config/gh-thylia-bot gh pr comment <number> --body-file <file>
```

## Set it up

Both keys belong to the owner.
No agent ever sees them.
The environments of step 1 have to exist before `thylia-bot.yml` is in `main`.
Otherwise GitHub makes them by itself at the first start, without the rule that protects the keys.

| Key | Where it goes | What it may do |
| --- | --- | --- |
| Token of the bot | The GitHub environment `thylia-bot` | Write in public repos where the bot is invited, but not change workflows |
| Token of Claude | The GitHub environment `claude` | Use the Claude plan of the owner |

1. **Agent, after a yes:** make the environments `claude` and `thylia-bot`, and allow only `main` there. Without that rule, every branch could use the keys. Run all three lines for each name. The last one has to print `main`:

   ```sh
   gh api --method PUT "repos/{owner}/{repo}/environments/<name>" -F "deployment_branch_policy[protected_branches]=false" -F "deployment_branch_policy[custom_branch_policies]=true"
   gh api --method POST "repos/{owner}/{repo}/environments/<name>/deployment-branch-policies" -f name=main
   gh api "repos/{owner}/{repo}/environments/<name>/deployment-branch-policies" --jq ".branch_policies[].name"
   ```

2. **Agent, after a yes:** allow `anthropics/claude-code-action@*` and `oven-sh/setup-bun@*`, which the first one uses, see [setting up GitHub](setup/github.md#before-the-first-push).
3. **Person:** sign in to GitHub as `thylia-bot`, and open [a new classic token](https://github.com/settings/tokens/new?scopes=public_repo&description=andromeda%20workflow). Leave only `public_repo` on, and let it end after a year or earlier. A fine-grained token does not work, because the repo belongs to another account.
4. **Person:** run this and paste the token. It is not shown:

   ```sh
   gh secret set THYLIA_BOT_TOKEN --env thylia-bot
   ```

5. **Person:** run `claude setup-token` and sign in. It prints a token that works for one year. Run this and paste it:

   ```sh
   gh secret set CLAUDE_CODE_OAUTH_TOKEN --env claude
   ```

6. **Agent, after the merge:** tag the bot in a draft with a small mistake in a comment of a `.ts` file in `apps/galaxy-access/`. Check that the answer and a Verified commit come, and that Checks and Tests run on it. A mistake in a page is not enough, because Tests do not run for pages. Make a second change there that stays, because Tests also do not run when the fix takes back everything in the draft.

When one of the tokens ends, the bot stops or says that it could not finish.
Then do step 3 and 4, or step 5, again.

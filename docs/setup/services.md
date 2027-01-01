---
title: Connecting the services
type: guide
---

# Connecting the services

For the owner of the repo, guided by an AI agent.

First find out what is already connected.
Show the person a list: ready, missing, and not needed yet.
Then go through the missing ones one at a time, in this order.
The person signs up, pays and enters passwords. You explain each click.

| Service | Needed for | How to check | What to do |
| --- | --- | --- | --- |
| GitHub | Rules, checks and security | Compare with [setting up GitHub](github.md) | Follow that page |
| GitHub Actions | Checks on every push | The "Checks" workflow has a green run on `main` | Push. The checks start by themselves |
| Linear | The board | The agent can list a team with the statuses in [board](../board.md) and the labels in [workflow](../workflow.md) | Follow [setting up Linear](linear.md) |
| Linear's GitHub integration | Moving tickets with pull requests | A test pull request moves its ticket | Part of the same page |
| CodeRabbit | Reviews and approvals of pull requests | It answers on a pull request, and the settings of [CodeRabbit](#coderabbit) are right | Install the GitHub app for this repo only, then follow [CodeRabbit](#coderabbit) |
| Kodus | More reviews, without a limit | It answers `@kody review` on a pull request | Install the GitHub app for this repo only, then follow [Kodus](#kodus) |
| Claude on GitHub | Answers and small fixes by [thylia-bot](../thylia-bot.md) | A comment with `@thylia-bot` on a pull request gets 👀 and then an answer | Follow [its setup](../thylia-bot.md#set-it-up). Needs a Claude plan |
| Renovate | Library updates | A pull request or issue from Renovate exists | Install the GitHub app for this repo only. Our config is in `renovate.json`, see [the decision](../decisions/library-updates.md) |
| Cloudflare | The [page with the reports](../decisions/evidence-and-reports.md#the-page-with-the-reports) of full runs | In a private window, the page asks for the login, and then shows the newest full run | Follow [Cloudflare](#cloudflare) |
| Devin | Doing tickets in the cloud | Linear has the labels that [start Devin](devin.md#labels-that-start-devin) | Follow [setting up Devin](devin.md). Needs a paid plan |

Come back later for Argos.
The repo cannot use it yet, see [tools](../tools.md).

## Cloudflare

It stores the reports of full runs, and shows them with [one login for everyone](../decisions/evidence-and-reports.md#one-login-for-everyone).
Do this with a yes of the owner, and before `publish-reports.yml` is in `main`.

**Person, first**, about 15 minutes:

- Make an account on [dash.cloudflare.com](https://dash.cloudflare.com/sign-up), with a login in two steps.
- Switch on **R2**. It asks for a bank card and for agreements, which only the person accepts. [Up to 10 GB](https://developers.cloudflare.com/r2/pricing/) are free.
- Choose the name for the address under **Workers & Pages**.
- Set a budget alert, because R2 has no limit that stops it.

Then there are two keys. The person makes and types them, and no agent ever sees them.

| Key | Where it goes | What it may do |
| --- | --- | --- |
| For the setup | Only into the command of step 2. Nobody saves it, and it ends after a day | Everything in the table of step 1 |
| For the uploads | The GitHub environment `reports`, which works only on `main` | Read, write and delete files in this one bucket |

1. **Person:** open [API Tokens](https://dash.cloudflare.com/profile/api-tokens), **Create Token, Create Custom Token**. Give it these rights, choose only your account under **Account Resources**, and let it end tomorrow under **TTL**:

   | Type | Right | Level |
   | --- | --- | --- |
   | Account | Account Settings | Read |
   | Account | Workers Scripts | Edit |
   | Account | Workers R2 Storage | Edit |

2. **Person:** run this, and paste the key:

   ```sh
   mise run report:setup
   ```

   It makes the bucket when it is missing, and puts the program online that shows the files, with the password from `fnox.toml`. It can run again.
   At the end it prints the address and the account ID.
3. **Agent:** make the environment on GitHub, and allow only `main` there. Without that rule, every branch could use the key. Save the address and the account ID, which are no secrets:

   ```sh
   gh api --method PUT repos/thuyen2908/andromeda/environments/reports -F "deployment_branch_policy[protected_branches]=false" -F "deployment_branch_policy[custom_branch_policies]=true"
   gh api --method POST repos/thuyen2908/andromeda/environments/reports/deployment-branch-policies -f name=main
   gh variable set REPORTS_ADDRESS --body "<address>"
   gh variable set CLOUDFLARE_ACCOUNT_ID --body "<account ID>"
   ```

4. **Person:** in Cloudflare, open **R2, Manage API Tokens, Create Account API Token**. Choose **Object Read & Write**, and only the bucket `andromeda-reports`.
   Cloudflare shows the two values only once. Each command asks for one, and does not show it:

   ```sh
   gh secret set R2_ACCESS_KEY_ID --env reports
   gh secret set R2_SECRET_ACCESS_KEY --env reports
   ```

5. **Agent:** after the merge, start "Publish reports" once by hand with `gh workflow run publish-reports.yml`.
6. **Person:** open the address in a private window, sign in, and open a report and a video.

### The key of Linear

"Publish reports" creates a ticket when an [unknown error comes often](../decisions/evidence-and-reports.md#the-reasons-of-failures).
Without this key, it says so in its log and goes on.

1. **Person:** in Linear, open [Settings, Security & access](https://linear.app/settings/account/security), and create a **Personal API key** with the name `andromeda reports`. Choose only the permissions **Read** and **Create and update issues**, and only the team **Andromeda**.
2. **Person:** Linear shows the key only once. This command asks for it, and does not show it:

   ```sh
   gh secret set LINEAR_API_KEY --env reports
   ```

3. **Agent:** start "Publish reports" once with `gh workflow run publish-reports.yml`. Its job `remind` fails when the key is wrong.

The key belongs to the person who made it, so Linear names them as the author of these tickets.

### The shared list of people and POS profiles

A second program, `andromeda-pool`, says [who and what is lent](../decisions/tests-at-the-same-time.md) to a test run.

1. **Person:** make a key for the setup like in step 1 above. It needs only **Account Settings, Read** and **Workers Scripts, Edit**.
2. **Person:** pull `main`, run this, and paste the key:

   ```sh
   mise run pool:setup
   ```

3. **Agent:** when the address that it prints is a new one, write it into `packages/pool/src/client.ts` and into the list of [hosts in Claude's cloud](cloud.md). Then `mise run pool:show` prints a table.

It can run again, after a change of the program or of `POOL_KEY` in `fnox.toml`.
Do that while no test runs, because a run that has started keeps the old key.

**In a new account**, there is nothing to copy, because the first run fills the new list.
No test may run from step 1 until the end of step 3, except one to try the new list:

1. Wait until no test runs, and until `mise run pool:show` has no time under `lentUntil`. Who has `true` under `leftBehind` can still be clocked in, so clock them out in the app. The new list does not know them.
2. Do the steps above.
3. When the new address is on `main`, delete the Worker `andromeda-pool` in the old account, after a yes of the owner. Otherwise an old checkout still borrows there, and two runs get the same person.

### Change or remove

- **To change the program of the reports** in `packages/report-site/src/worker.ts`, do steps 1 and 2 of the reports again. GitHub cannot do it, because its key opens only the bucket.
- **To take the page down**, delete the Worker `andromeda-reports` under **Workers & Pages**. The bucket stays.

## CodeRabbit

Its config is in `.coderabbit.yaml`, see [the decision](../decisions/code-review.md).
Three settings are not in that file:

| Where | Setting | Why |
| --- | --- | --- |
| CodeRabbit, **Review**, the repo, **Configuration source** | The default branch, and **Allow configuration changes from trusted PRs** off | A pull request cannot loosen the rules for its own review. The switch only shows up after choosing the branch, and is on at first |
| CodeRabbit, **Review, PR Automations** | None | They could merge or change code |
| Devin, **Settings, Devin, Responding to bots** | Only `coderabbitai[bot]` and `kody-ai[bot]`, the bot of Kodus | Devin sees the findings, and answers no other bot |

An answer does not prove that approvals work. Check these once, and again after a change of the rules on GitHub:

- [ ] GitHub counts an approval of CodeRabbit
- [ ] A new commit removes that approval
- [x] CodeRabbit does not approve a change of the files that guard the repo, also when it has no findings. Seen on 2026-12-26

## Kodus

Its config is `kodus-config.yml`, see [the decision](../decisions/code-review.md#kodus-for-every-pull-request), and its rules in `.kody/rules` point to our pages, so each rule is written once.
These settings are not in the file:

| Where | Setting | Why |
| --- | --- | --- |
| **Repositories** | Only `andromeda` | It needs no other repo |
| **Code review, General**, for this repo | **Prefer kodus-config.yml settings**: on | Otherwise it never reads the file |
| **Code review, Kody Rules, Configuration**, for this repo | **Generate from past reviews**: off | Otherwise Kodus writes rules of its own from old review comments. It cannot be set in the file |
| **Code review, General** and **What Kody writes**, for all repos | **Automated code review** and **Write a summary on every pull request**: off | When Kodus cannot read the file, it must not review every push or replace our descriptions |
| **AI providers** | OpenRouter, with a key of its own that has a limit | Another company holds this key, and it pays every review |
| **AI providers**, each model, **Advanced settings** | **Thinking**: Medium | It starts as "Off", also for models that need it to find bugs |
| **AI providers**, any model, **Advanced settings** | **Pin providers**: `mistral/zdr, moonshotai/mxfp4, moonshotai, fireworks`. **Allow fallbacks**: off | Many hosts offer the same model in different quality. The first three are the makers, and `zdr` means that Mistral does not keep our data. Fireworks runs DeepSeek |
| **Code review, Routing** | Default model: Kimi K3.2 Flash. Fallback model: DeepSeek V4.1 Flash 1214. Every task uses the default | When Kimi fails, the review runs on DeepSeek |
| **Repositories, PR author filters** | Nobody is excluded | The [seats](../decisions/code-review.md#kodus-for-every-pull-request) decide already whose pull requests get a review |
| **Billing, PR licenses** | One seat, for `thuyen2908`. **Auto-assign licenses**: off | Otherwise Devin or Renovate could take a free seat |

All models share one list under **Pin providers**, although you see it in each model.
So a new model needs its host in that list, or none of its reviews can run.
**Test** does not notice this, because it does not call the model.
Look at the first review instead.

## Who may write in the repo

The repo is public, and Kodus lets everyone who can comment start a review on our money.
So GitHub allows only collaborators to comment, and to open issues and pull requests.
Bots such as CodeRabbit still can.
GitHub allows this for 6 months at most, and it ends on 2027-06-26.
The owner's agent renews it a week earlier, so that there is no day without it.
The 6 months then start again:

```sh
gh api -X PUT "repos/{owner}/{repo}/interaction-limits" -f limit=collaborators_only -f expiry=six_months
```

## When you cannot check something

Ask the person.
Do not guess that it works.

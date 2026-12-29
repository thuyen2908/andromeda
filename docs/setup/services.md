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
| Claude on GitHub | Answers and small fixes by [thylia-bot](../thylia-bot.md). Not set up yet | A comment with `@thylia-bot` on a pull request gets 👀 and then an answer | Follow [its setup](../thylia-bot.md#set-it-up). Needs a Claude plan |
| Renovate | Library updates | A pull request or issue from Renovate exists | Install the GitHub app for this repo only. Our config is in `renovate.json`, see [the decision](../decisions/library-updates.md) |
| Cloudflare | The [page with the reports](../decisions/evidence-and-reports.md#the-page-with-the-reports) of full runs | The page asks for a login, and then shows the newest full run | Follow [Cloudflare](#cloudflare) |
| Devin | Doing tickets in the cloud | Devin can be picked as assignee in Linear | Follow [setting up Devin](devin.md). Needs a paid plan |

Come back later for keys for secrets, OpenRouter for the tests with AI, and Argos.
The repo cannot use them yet, see [tools](../tools.md).

## Cloudflare

It stores the reports of full runs, and shows them only to people who signed in.
Do this with a yes of the owner, and before `publish-reports.yml` is in `main`.

**Person, first**, about 15 minutes:

- Make an account on [dash.cloudflare.com](https://dash.cloudflare.com/sign-up), with a login in two steps.
- Switch on **R2** and **Zero Trust** with its free plan. Both ask for a bank card and for agreements, which only the person accepts. [Up to 10 GB](https://developers.cloudflare.com/r2/pricing/) and 50 people are free.
- Choose the name for the address under **Workers & Pages**.
- Change the team name under **Zero Trust, Settings, Team domain**. Cloudflare chooses a random one without asking, and it is in the address of the login page. Change it before the setup.
- The title of the login page is a setting of its own, and keeps the random name: **Zero Trust, Reusable components, Custom pages, Access login page, Your organization's name**.
- Set a budget alert, because R2 has no limit that stops it.

Then there are three keys. The person makes and types them, and no agent ever sees them.

| Key | Where it goes | What it may do |
| --- | --- | --- |
| For the setup | Only into the command of step 2. Nobody saves it, and it ends after a day | Everything in the table of step 1 |
| For the uploads | The GitHub environment `reports`, which works only on `main` | Read, write and delete files in this one bucket |
| For the people | The same environment | Say who may open the reports, and sign people out |

1. **Person:** open [API Tokens](https://dash.cloudflare.com/profile/api-tokens), **Create Token, Create Custom Token**. Give it these rights, choose only your account under **Account Resources**, and let it end tomorrow under **TTL**:

   | Type | Right | Level |
   | --- | --- | --- |
   | Account | Account Settings | Read |
   | Account | Workers Scripts | Edit |
   | Account | Workers R2 Storage | Edit |
   | Account | Access: Apps and Policies | Edit |
   | Account | Access: Organizations, Identity Providers, and Groups | Edit |

2. **Person:** run this, paste the key, and type the email address that may open the reports:

   ```sh
   mise run report:setup
   ```

   It makes the bucket, puts the program online that shows the files, switches on the code by email, and puts the login in front. It can run again, and then makes only what is missing.
   It stops when a login "Test reports" is there that guards something else, or lets in more than our group.
   At the end it says whether the login works, and prints the address and the account ID.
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

5. **Person:** make the key for [the people](../decisions/evidence-and-reports.md#who-may-open-it). Open [API Tokens](https://dash.cloudflare.com/profile/api-tokens), **Create Token, Create Custom Token**, with one right: **Account, Access: Organizations, Identity Providers, and Groups, Edit**. Choose only your account, and no end, or a reminder to make a new one:

   ```sh
   gh secret set CLOUDFLARE_ACCESS_TOKEN --env reports
   ```

   Add your own address first, see [open the reports](../onboarding.md#open-the-reports). The first run takes out everyone who is not in the list, also you.
6. **Agent:** after the merge, start "Publish reports" once by hand with `gh workflow run publish-reports.yml`.
7. **Person:** open the address, type the email address, then the code from the email. Then open it in a private window, where only the login page may appear.

- **To change the program** in `packages/report-site/src/worker.ts`, do steps 1 and 2 again. GitHub cannot do it, because its key opens only the bucket.
- **Who may open the reports** stands only in the rule group "People who can open the reports", under **Zero Trust, Access controls, Policies, Rule groups**. A login lasts one month.
- **To take the page down**, delete the Worker `andromeda-reports` under **Workers & Pages**, and the login "Test reports" under **Zero Trust, Access controls, Applications**. The bucket stays.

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
| **Code review, Routing** | Default model: Kimi K3.2 Flash. Fallback model: DeepSeek V4.1 Flash 1214. Every task uses the default | When Kimi fails, the review runs on DeepSeek. Heavy mode is only for the trial and the Teams plan |
| **Repositories, PR author filters** | Nobody is excluded | Devin and Renovate are bots, and open pull requests too |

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

---
title: Two AI tools review our code
type: decision
date: 2026-12-26
---

# Two AI tools review our code

GitHub wants one approval for each pull request, and nobody can approve their own.
With the approval of a tool, a small team does not have to wait for a second person.
The owner of the repo asked for this on 2026-12-26, and for a second tool on the same day, because one free tool is not enough reviews.

## Rules for every tool

The tool can change, and these stay:

| Choice | Why |
| --- | --- |
| The agent that made the change decides [how risky it is](../pull-requests.md#how-risky-is-it), and with that which tools review it | Reviews are scarce or cost money. The owner trusts the agent with this, with clear questions to answer |
| A tool approves only up to **low** risk, and never a change of the files that guard the repo | A riskier change needs the eyes of a person. Otherwise a pull request could loosen the rules and get approved by them |
| Nobody can order an approval of their own pull request with a comment | Agents may use the account of a person |
| New commits remove an approval | Otherwise something could be added after the review |
| No tool merges or changes code | The agent that wrote the change also fixes it, because it knows the ticket |
| The agent closes each finding, with the commit that fixed it or with the reason why it is wrong. A finding without a thread gets its answer in a comment. It names the wrong ones to the person | An open thread always means work that is left. The owner chose this on 2026-12-27, because findings that waited only for a click held up the merge. It also counts for a [night](../../.agents/skills/night-run/SKILL.md), when the person reads the reasons only in the morning |
| At most three reviews from each tool: one, one after the fixes, and one more when something is still open | Two AI tools can go on forever, and use up our limits. The owner chose three |
| Each tool reads our own rules: `AGENTS.md`, and our pages about code, tests and writing | They are written only once. Add an extra instruction for the tool only when it misses the same thing twice |

[thylia-bot](thylia-bot.md) is none of these tools.
It can fix something small when a person asks, and its review does not replace one of theirs.

To change a tool, change the first lines of `packages/repo-setup/src/review.ts`, its config, this page, and the lines about it in [tools](../tools.md), [services](../setup/services.md) and [GitHub](../setup/github.md).

## CodeRabbit, for a high risk

It is free for public repos, without a card, and its config is `.coderabbit.yaml`.
A repo with less than 10 stars gets no review by itself, so our agents ask for it.
Its [free limit](https://docs.coderabbit.ai/management/plans) is 1 to 10 reviews an hour, depending on the stars.
We got about one.
A new account also starts with a trial of the paid plan, ours until 2027-01-08.
Look then whether it still answers.

## Kodus, for every pull request

It has no limit, because we pay the AI model with our own key from OpenRouter.
Its config is `kodus-config.yml`.
It approves when it finds no risk and none of its findings is open, and it asks for changes only when a finding is critical.

| Model | What it does |
| --- | --- |
| Kimi K3.2 Flash | Everything: the reviews, the check of our own rules, and the question how risky a change is. The owner chose it on 2026-12-28 |
| DeepSeek V4.1 Flash 1214 | Only when Kimi fails |

We use the [Teams plan](https://docs.kodus.io/en/how_to_use/pricing), with one seat for $10 a month.
The owner bought it on 2027-01-02, after some days with the free plan.
It adds three things:

- **Risk:** Kodus judges each change, also with our own criteria in the config. That can differ from what the agent wrote in the pull request.
- **Heavy mode:** a risky change gets a deeper review. Kodus says that it costs about 2.5 times as much on our key, and finds one more real problem in every second pull request.
- **Approvals that depend on the risk:** it never approves a risky change, one of the files that guard the repo, or one that it does not review, such as `pnpm-lock.yaml`. The list is `approvalSensitivePaths` in the config. An agent may close findings with a reason, and then Kodus can approve. So its approval is an opinion, and never the yes of a person.

**A seat belongs to the person who opens the pull request**, and not to the one who asks for the review.
Kodus skips the pull requests of everybody else with "User Not Licensed", also those that Devin and Renovate open under their own names.
A new seat costs money only when the owner buys it, under **Billing**.

**Back to the free plan:** it has no seats and reviews the pull requests of everybody.
But it knows neither the risk nor the files that guard the repo, so its approval would only mean "I found nothing".
So first switch off `pullRequestApprovalActive` and `riskAssessmentActive` in `kodus-config.yml`, like [pull request 84](https://github.com/thuyen2908/andromeda/pull/84) did.

The [benchmark of Kodus](https://codereviewbench.com/leaderboard) uses the same tool as we do, with 250 known bugs.
We looked on 2026-12-27:

| Model | Bugs found, normal and heavy | Comments that are right | Cost of a review |
| --- | --- | --- | --- |
| Mistral 5 Flash | 43%, 53% | 71%, 58% | $0.14, $0.31 |
| DeepSeek V4.1 Flash 1214 | 37%, 50% | 66%, 60% | $0.14, $0.32 |
| Kimi K3.1 Pro | 51%, 56% | 75%, 64% | $1.24, $2.31 |

In heavy mode, Mistral finds almost as much as Kimi K3.1 Pro for a seventh of the price.
Kimi K3.2 Flash is newer than the benchmark, so we compared it ourselves.

### Our own numbers

| Pull request | Reviewer, in the order of the reviews | Right | True, but small | Wrong | Time | Cost |
| --- | --- | --- | --- | --- | --- | --- |
| [19](https://github.com/thuyen2908/andromeda/pull/19) | CodeRabbit | 5 | 3 | 1 | 7 minutes | Free |
| 19 | Kimi K3.1 Pro, heavy | 2 | 1 | 4 | 8 minutes | $1.14 |
| 19 | Mistral 5 Flash | 3 | 1 | 0 | 3 minutes | $0.05 |
| [22](https://github.com/thuyen2908/andromeda/pull/22) | Mistral 5 Flash | 1 | 1 | 2 | 6 minutes | Not known |
| 22 | Mistral 5 Flash, heavy | 2 | 3 | 4 | 6.5 minutes | Not known |
| 22 | Kimi K3.2 Flash | 0 | 1 | 5 | 8.5 minutes | Not known |
| [32](https://github.com/thuyen2908/andromeda/pull/32) | Mistral 5 Flash, heavy | 0 | 0 | 0 | 3 minutes | $0.17 |
| 32, a copy | Kimi K3.2 Flash, heavy | 2 | 0 | 0 | 3.5 minutes | $0.16 |
| [33](https://github.com/thuyen2908/andromeda/pull/33) | Mistral 5 Flash, heavy | 0 | 3 | 3 | 4.5 minutes | $0.12 |
| 33, a copy | Kimi K3.2 Flash, heavy | 0 | 1 | 1 | 2.5 minutes | $0.07 |
| 33, after Mistral | CodeRabbit | 2 | 2 | 0 | 9.5 minutes | Free |
| [44](https://github.com/thuyen2908/andromeda/pull/44) | Mistral 5 Flash | 0 | 3 | 0 | 3 minutes | Not known |
| 44, a copy | Kimi K3.2 Flash | 0 | 0 | 0 | 1.5 minutes | Not known |

Until 2026-12-28, Kodus also checked our own rules with Mistral, for about $0.06 to $0.10 per review.
From 32 on, the cost includes that check, and the findings of that check are not counted.

**The numbers of 19 and 22 are not fair to a model that came later.**
Kodus [does not repeat](https://docs.kodus.io/en/how_to_use/code_review/learning/kody_learning) what it already said on the same pull request, whichever model said it.
So Kimi K3.2 Flash could not name the leak of a code that Mistral had found before.

The three fair comparisons, 32, 33 and 44, without the check of our own rules:

| | Right | True, but small | Wrong |
| --- | --- | --- | --- |
| Kimi K3.2 Flash | 2 | 1 | 1 |
| Mistral 5 Flash | 0 | 6 | 3 |

Kimi says less, and what it says is more often useful.
Mistral names more small things.
So the owner chose Kimi, although all three pull requests are small.
Any model can be wrong, so agents try a finding before they fix it.

To compare another model later:

1. Before the first review, make a branch with the same changes for each other model. Add an empty commit with `[skip ci]`, so that the tests do not run twice, and only then open a draft from it.
2. Choose the model in the panel of Kodus, and ask for the review in the draft with `@kody review --balanced`, or `--heavy` when the original had a heavy one. The choice counts for every pull request, so open no other one until it is done.
3. Set the model back.
4. Look at the usage page of Kodus, if this model did the review and not the backup.
5. Try every finding, add a line for each model to the table, and close the drafts.


## Others we looked at

Prices from their own pages on 2026-12-26.
The numbers are from the two tests of the [Martian benchmark](https://codereview.withmartian.com/): real public pull requests of the last month, and 50 bugs that are hard to find.
The first number says how many of the comments were useful, the second how many of the problems the tool found.

| Tool | Price | Real pull requests | Hard bugs | For us |
| --- | --- | --- | --- | --- |
| CodeRabbit | Free for public repos. Paid: $1 per 25 files, up to $5 per review | 73%, 68% | 33%, 60% | Free, and it finds the most in real pull requests |
| [Kodus](https://kodus.io/en/pricing/) | Free, without a limit, when we pay the AI model with our own key, also from OpenRouter. About $0.10 per review with DeepSeek Flash, $0.85 with Claude Sonnet | 76%, 63% | 59%, 39% | More reviews without a limit. Another company holds our key, so that key has a small limit |
| [GitHub Copilot](https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing) | $10 a month with $15 of use. About $0.25 for a light review, $1.50 for a normal one | 78%, 62% | 39%, 67% | No waiting, and one switch in GitHub |
| [Qodo](https://www.qodo.ai/pricing/) | $30 a month for about 19 reviews, then about $1.55 each | 75%, 51% | 55%, 62% | Good with hard bugs, but the most expensive of these |
| [PR-Agent](https://github.com/The-PR-Agent/pr-agent) | The program is free, we pay the AI model with our own key | Not tested | Not tested | The key stays in our own GitHub secrets. It sees little more than the change itself, and we would tune it ourselves |

---
title: An AI tool reviews our code
type: decision
date: 2026-12-26
---

# An AI tool reviews our code

GitHub wants one approval for each pull request, and nobody can approve their own.
With the approval of a tool, a small team does not have to wait for a second person.
The owner of the repo asked for this on 2026-12-26.

## Rules for every tool

The tool can change, and these stay:

| Choice | Why |
| --- | --- |
| The agent that made the change decides [whether it needs a review](../pull-requests.md#does-it-need-a-review) | Reviews are scarce or cost money. The owner trusts the agent with this, with clear questions to answer |
| The tool approves only up to **low** risk, and never a change of the files that guard the repo | A riskier change needs the eyes of a person. Otherwise a pull request could loosen the rules and get approved by them |
| Nobody can order an approval of their own pull request with a comment | Agents may use the account of a person |
| New commits remove an approval | Otherwise something could be added after the review |
| The tool does not merge, and does not change code | The agent that wrote the change also fixes it, because it knows the ticket |
| The agent closes the thread of a finding that it fixed, and names the commit. A finding that it did not fix stays open | Open threads show what is left to do, and nothing is hidden |
| At most three reviews: one, one after the fixes, and one more when something is still open | Two AI tools can go on forever, and use up our limits. The owner chose three |
| It reads our own rules: `AGENTS.md`, and our pages about code, tests and writing | They are written only once. Add an extra instruction for the tool only when it misses the same thing twice |

To change the tool, change the first lines of `packages/repo-setup/src/review.ts`, its config, this page, and the lines about it in [tools](../tools.md), [services](../setup/services.md) and [GitHub](../setup/github.md).

## The tool now: CodeRabbit

It is free for public repos, without a card, and its config is `.coderabbit.yaml`.
A repo with less than 10 stars gets no review by itself, so our agents ask for it.
Its [free limit](https://docs.coderabbit.ai/management/plans) is 1 to 10 reviews an hour, depending on the stars. We got about one.
A new account also starts with a trial of the paid plan, ours until 2027-01-08. Look then whether it still answers.

## Others we looked at

Prices from their own pages on 2026-12-26.
"Useful" and "found" are from the [Martian benchmark](https://codereview.withmartian.com/) of real public pull requests in the last month: how many of the comments led to a change, and how many of the needed changes the tool found.

| Tool | Price | Useful | Found | For us |
| --- | --- | --- | --- | --- |
| CodeRabbit | Free for public repos. Paid: $1 per 25 files, up to $5 per review | 73% | 68% | Best result, and free |
| [GitHub Copilot](https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing) | $10 a month with $15 of use. About $0.25 for a light review, $1.50 for a normal one | 78% | 62% | The best second tool: no waiting, and one switch in GitHub |
| [Qodo](https://www.qodo.ai/pricing/) | $30 a month for about 19 reviews, then about $1.55 each. Public projects can apply for free use | 75% | 51% | More expensive, and it finds less |
| [PR-Agent](https://github.com/The-PR-Agent/pr-agent) | The program is free, we pay the AI model | Not tested | Not tested | Cheap, but we would run and tune it ourselves. It started at Qodo, and volunteers keep it going |

---
title: CodeRabbit may approve, a person merges
type: decision
date: 2026-12-26
---

# CodeRabbit may approve, a person merges

GitHub wants one approval for each pull request, and nobody can approve their own.
With CodeRabbit's approval, a small team does not have to wait for a second person.
The owner of the repo asked for this on 2026-12-26.

| Choice | Why |
| --- | --- |
| The agent that made the change decides [whether it needs a review](../pull-requests.md#does-it-need-a-review) | Reviews are scarce, and CodeRabbit names the risk only after it used one. The owner trusts the agent with this, with clear questions to answer |
| It approves only up to **low** risk | A riskier change needs the eyes of a person. The config tells it what is risky here |
| It never approves a change of the files that guard the repo | Otherwise a pull request could loosen the rules and get approved by them. They are listed in `.coderabbit.yaml` |
| Nobody can order an approval of their own pull request with a comment | Agents may use the account of a person |
| New commits remove an approval | Otherwise something could be added after the review |
| It does not merge, and does not change code | Merging stays with a person. The agent that wrote the change also fixes it, because it knows the ticket |
| The agent closes the thread of a finding that it fixed, and names the commit. A finding that it did not fix stays open | Open threads show what is left to do, and nothing is hidden |
| At most three reviews: one, one after the fixes, and one more when something is still open | Two AI tools can go on forever, and use up our limits. The owner chose three |

It reviews with our own rules, so they are written only once: `AGENTS.md`, and our pages about code, tests and writing.
Add an extra instruction for it only when it misses the same thing twice.

## Cost

CodeRabbit is free for public repos, without a card.
A new account also starts with a trial of the paid plan, ours until 2027-01-08.
The docs do not say clearly what happens to a public repo on that day, so look then whether it still answers.
A repo with less than 10 stars gets no review by itself, also during the trial. So [our agents ask for it](../pull-requests.md#ask-coderabbit-for-a-review).

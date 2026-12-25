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
| Renovate | Library updates | A pull request or issue from Renovate exists | Install the GitHub app for this repo only. Our config is in `renovate.json`, see [the decision](../decisions/library-updates.md) |
| Devin | Doing tickets in the cloud | Devin can be picked as assignee in Linear | Follow [setting up Devin](devin.md). Needs a paid plan |

Come back later for GitHub Pages, keys for secrets, OpenRouter and Argos.
The repo cannot use them yet, see [tools](../tools.md).

## CodeRabbit

Its config is in `.coderabbit.yaml`, see [the decision](../decisions/coderabbit-approves.md).
Three settings are not in that file:

| Where | Setting | Why |
| --- | --- | --- |
| CodeRabbit, **Review**, the repo, **Configuration source** | The default branch, and **Allow configuration changes from trusted PRs** off | A pull request cannot loosen the rules for its own review. The switch only shows up after choosing the branch, and is on at first |
| CodeRabbit, **Review, PR Automations** | None | They could merge or change code |
| Devin, **Settings, Devin, Responding to bots** | Only `coderabbitai[bot]` | Devin sees the findings, and answers no other bot |

An answer does not prove that approvals work. Check these once, and again after a change of the rules on GitHub:

- [ ] GitHub counts an approval of CodeRabbit
- [ ] A new commit removes that approval
- [x] CodeRabbit does not approve a change of the files that guard the repo, also when it has no findings. Seen on 2026-12-26

## When you cannot check something

Ask the person.
Do not guess that it works.

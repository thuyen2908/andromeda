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
| Linear | The board | The Linear MCP server lists a team with the statuses in [board](../board.md) and the labels in [workflow](../workflow.md) | Follow [setting up Linear](linear.md) |
| Linear's GitHub integration | Moving tickets with pull requests | A test pull request moves its ticket | Part of the same page |
| CodeRabbit | Comments on pull requests | It answers on a pull request | Install the GitHub app for this repo only. Keep automatic fixes off. It is free for public repos, but under 10 stars it starts only [when someone asks](../pull-requests.md#ask-coderabbit-for-a-review) |
| Renovate | Library updates | A pull request or issue from Renovate exists | Install the GitHub app for this repo only. Our config is in `renovate.json`, see [the decision](../decisions/library-updates.md) |
| Devin | Doing tickets in the cloud | Devin can be picked as assignee in Linear | Follow [setting up Devin](devin.md). Needs a paid plan |

Come back later for GitHub Pages, keys for secrets, OpenRouter and Argos.
The repo cannot use them yet, see [tools](../tools.md).

When you cannot check something, ask the person.
Do not guess that it works.

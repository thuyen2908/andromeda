---
title: Renovate updates our libraries once a week
type: decision
date: 2026-12-26
---

# Renovate updates our libraries once a week

Renovate looks for new versions of our packages, tools and GitHub actions.
Its config is `renovate.json`.

| Choice | Why |
| --- | --- |
| Built on `config:best-practices` | The [makers of Renovate recommend it](https://docs.renovatebot.com/upgrade-best-practices/). It also refreshes the lock files every week, warns about packages that nobody maintains, and keeps the config up to date |
| On Monday before 9 in the morning, Vietnam time | One moment a week to look at updates, and no noise in between |
| All small updates in one pull request | They rarely break something, and one review is enough |
| Each major update in its own pull request | It often needs changes in our code |
| Nothing younger than 7 days | A hijacked package is usually found within days. mise and pnpm wait just as long. The base config waits only 3 days, so our own rule must stay. Updates that close a security hole do not wait |
| No pull request before our checks are green | An update that cannot be installed is no work for a person yet. It waits under "Pending Status Checks" in the Dependency Dashboard, and one bad package can hold back all small updates of the week. So look there when no pull request comes for two weeks |
| Never merged by itself | Merged only after the yes of a person |

Two versions stand in two files each: `hk` in `mise.toml` and `hk.pkl`, and `pnpm` in `mise.toml` and `package.json`.
Renovate changes both files together, so each of the two gets its own pull request. The lock files get one too.

Renovate keeps an overview in an issue on GitHub, the **Dependency Dashboard**.
That issue is not a ticket, so leave it open.

Dependabot only warns about security holes. It opens no pull requests, or we would get two for the same update.

Its first pull requests came on 2026-12-28, and their commits were **Verified**.
`main` accepts no others.
When two of them change neighboring lines, the second one has a conflict after the first merge.
Renovate repairs that by itself within some minutes.

One package is left out: `chokidar`, which `playwright-bdd` needs.
We hold it at an older version in `pnpm-workspace.yaml`, because the next one was published without a proof of its origin.
Renovate tried to change it anyway, and pnpm then refused all small updates of that week.

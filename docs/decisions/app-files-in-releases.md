---
title: App files are in GitHub Releases
type: decision
date: 2026-12-24
---

# App files are in GitHub Releases

App files are too big for git.
A release takes files of up to 2 GB, costs nothing extra, and uses the same accounts and rights as the repo.

- Git LFS keeps every version forever and has paid limits.
- A cloud bucket needs another account, keys and rules.

`builds.json` in git says which versions we test, so adding or dropping one goes through a pull request.

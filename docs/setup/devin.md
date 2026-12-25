---
title: Setting up Devin
type: guide
---

# Setting up Devin

Nobody has followed this page yet.
Correct it while you do.
Do it when the first tests run, because Devin costs money from the first day.

Devin is an AI developer with its own computer in the cloud.
One conversation with it is a **session**.
A **blueprint** is the file that tells Devin how to prepare its computer.

1. **Person:** sign up at [app.devin.ai](https://app.devin.ai) and choose the Pro plan, for one person.
2. **Person:** in **Settings, Connections**, connect GitHub for this repo only, and Linear for this team only.
3. **Agent:** write `.devin/blueprint.yaml`, which installs mise and runs `mise run setup`.
4. **Together:** set the default skill for Linear to `tickets-claim`. If Devin does not offer skills from the repo there, create a Devin skill with one line: "Follow the skill `tickets-claim` in the repo."
5. **Person:** give Devin its own private key for the secrets, when they are set up.
6. **Together:** let Devin sign its commits, because `main` accepts no others. It needs a GPG key in its environment, on a GitHub account of its own, see [commit signing](https://docs.devin.ai/integrations/gh#commit-signing).
7. **Together:** assign one small ticket to Devin. Check that it works on a branch, runs `mise run check`, opens a pull request whose commits are **Verified**, and does not merge.

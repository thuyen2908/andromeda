---
title: Devin in the cloud, Claude Code locally
type: decision
date: 2026-12-23
---

# Devin in the cloud, Claude Code locally

A ticket is done in one of two ways, and both use the same skills.

- **Devin** starts when a ticket gets [its label](../workflow.md#which-agent-in-devin) in Linear. It has a browser. An Android emulator needs its own setup, and an iOS simulator needs a macOS session. The link with Linear needs a paid plan.
- **Claude Code** runs on a developer's machine. The person starts it, or opens a ticket in it with a button in Linear. Linear's Workbench can start it too, but is a beta that we have not tried. Claude Code can also run [in the cloud](../setup/cloud.md).

Codex may replace Claude Code, so instructions stay in `AGENTS.md` and `.agents/skills`, which Codex and Devin read too.

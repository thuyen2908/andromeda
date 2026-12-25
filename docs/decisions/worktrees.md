---
title: Each ticket gets a worktree
type: decision
date: 2026-12-24
---

# Each ticket gets a worktree

An agent that works in the main checkout blocks it for everyone else, and mixes its changes with yours.
A worktree per ticket avoids both.

People use different tools, such as Orca, Paseo, Claude Code or a plain terminal.
Each one keeps worktrees in its own place, and has its own file for setup commands.
So we do not choose the tool or the folder.
The repo only says when to use a worktree, and a git hook prepares it.

App files are the only thing that worktrees share, through a link that `mise run setup` makes on macOS.
They are large, and a file that someone adds in a worktree must not disappear with it.
On Windows there is no link. Our test showed that git leaves the worktree behind when it holds one, and others report that git deleted the shared files.
Packages come from pnpm's store, and skills are copied, so that a ticket can change them.

The hook runs only for code that is in `main`.
The repo is public, and looking at a stranger's branch must not run their code.
That is why it is in the local git settings and not in `hk.pkl`, which a branch can change.

The hook needs Git 2.54 or newer, and `mise run setup` to have run once in the main checkout.
A tool that switches off git hooks needs `mise run setup` as its own setup command.

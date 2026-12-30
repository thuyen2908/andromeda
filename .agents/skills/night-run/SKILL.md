---
name: night-run
description: Prepares work that an agent does alone while the person sleeps or is away, so that one yes covers the whole run and nothing stops for a question. Use when someone asks "what permissions do you need for tonight", "work tonight without me", "I am going to sleep, go on alone", or wants a long run without them.
---

# Night run

One unexpected question can stop a whole night. It happened to us: a run stood still for five hours, because one command asked for permission.
So everything that could ask, asks before the person leaves.

An agent may already do most things here [without asking](../../../docs/workflow.md#what-an-agent-may-do). The list below is only about the rest.

## 1. Plan the night

Read the handoff note in `.scratch/`, the open tickets and the open pull requests.
Pick work that fits, in order, each with what done looks like. Take more than you think you can finish, because a blocked step must not end the night.

## 2. Try every kind of command now

Run one harmless call of each kind that the night needs, so that a question appears while someone can still answer it:

- GitHub with the account of this repo, a push to your own branch
- the board
- a secret: `fnox exec --only STAGING_WEB_URL -- node --version`. When 1Password asks for a fingerprint, it will ask again after some minutes. Then the key has to be in a place that does not ask, or the work with secrets waits for the morning
- a test on staging, and the Android emulator
- adding a package, and a page on the web

What asks, goes into the list. Never try something destructive only to see whether it asks.

## 3. Show one list

Keep it to one screen, and leave out what you may do anyway:

| Part | What goes in |
| --- | --- |
| Tonight | The plan, one line per step |
| I need your yes for | Each action with its exact target, what cannot be undone, and what it costs. Usually: which pull requests may be merged, and how much AI money the tests may use. Name the ones that change [files that guard the repo](../../../docs/pull-requests.md#merge), and say what changes there |
| Only you can do, now | Signing in, keys, passwords, plugging in the computer and keeping it awake |
| I will not do | What stays for the morning, and why |

End with one text to copy, in the first person:

```text
Yes for tonight, until I write again: 1. merge pull requests 14 and 15 when they are ready to merge. 2. ...
```

A simple "yes" is enough for you. But a tool that checks each command, such as auto mode in Claude Code, reads the words of the person, and lets a merge or a deletion through only when they name it. So offer the text.

## 4. Before you start

1. Write the approved list into the handoff note, word for word, and until when it counts, such as "until 2026-12-27 08:00". A long conversation gets shortened, and the yes would be lost.
2. Start what can run at the same time, such as a review that waits for its limit.
3. Say good night in one line, with what is there in the morning.

## 5. During the night

- **Ask nothing.** Choose what can be undone, write down the choice, and go on.
- **The list is the limit**, together with what you may do anyway. Something new and risky waits for the morning.
- **One command, one purpose.** A long command with one risky part stops everything.
- **Blocked? Do not look for a way around it.** Write it down and take the next step of the plan.
- When staging refuses a sign-in, stop everything that signs in.
- Update the handoff note after each step.

The yes ends when the person writes again, or at the time in the note. When you start again from the note and cannot tell whether it still counts, it does not: do not merge.

## 6. In the morning

Say what is done and what is not, then the choices you made, and what was blocked with the exact command.
When the same thing will be blocked again, suggest the rule that allows it. The person changes the settings, never you.

---
title: Writing rules
type: guide
---

# Writing rules

How to add, change and remove a rule for people and agents.
Every rule costs attention, so we keep few.

## When to add one

Add a rule when the same mistake happened twice, or when a person asks for it.
Do not add one for a mistake that only might happen.

When you find one while working on another ticket, do not add it there.
Create a `repo:docs` ticket in Backlog that names the two cases, so that a person decides.
The new rule then gets a pull request of its own, which a person approves.
Agents that add rules by themselves soon leave more rules than anyone reads.

## Where it goes

Take the first one that fits:

| The rule | Goes into |
| --- | --- |
| A tool can check it | A check: a lint rule, a type, a test, or a script in `mise run check` |
| It belongs to one kind of work | The page or the skill for that work |
| Every task needs it | One line under "Rules" in `AGENTS.md` |

Text can be forgotten, and a failing check cannot.
When you write a check, its message says how to fix the problem.

## How to write it

- Say what to do, and why when it is not obvious.
- Make it something that a reader can check. "Up to 70 characters", not "keep it short".
- Look for a rule that already says it, or says the opposite. When a rule exists and is ignored, do not write it again: turn it into a check, or move it to where the work happens.

Then give a fresh agent a small task that needs the rule, and see if it follows it.

## When to remove one

- A check does the job now.
- It is about a tool that we do not use any more.
- Agents do it right without the rule. Try that when a new model comes out.

---
title: Pull requests
type: guide
---

# Pull requests

Agents write most of our pull requests, and a person reads each one.
Write for that person: they have not seen your work, and little time.

The title and the description become the commit message on `main`, so they stay in the history.
Messages of single commits in the branch do not matter.

## Title

`<area>: <what changed>`, in up to 70 characters.

- **Area** is the part that a reader would search for: the feature of the app, such as `tickets` or `payroll`, or `app files`, `skills`, `docs`, `checks` or `setup`. Renovate uses `dependencies`.
- Start the area and the text after it with a small letter. Names keep their capitals, such as Linear.
- Say what is different now, not what you did.
- No types such as `feat:` or `fix:`, and no ticket ID.

| Good | Not good | Why not |
| --- | --- | --- |
| tickets: test closing a $0.00 ticket on web | test(tickets): add zero ticket spec | The type says nothing new |
| app files: refuse builds for real iPhones | Update inspect.ts | Names a file, not the change |
| docs: explain how to get a key for secrets | AND-12 docs changes | Nobody knows what AND-12 was |

## Description

Fill in every part of `.github/pull_request_template.md`.

- **Short.** The reviewer can read the diff, so do not describe it line by line. Aim for less than 20 lines.
- **Proof, not claims.** "`mise run check`: all 7 checks pass" helps. "Everything works" does not. Say what you did not run.
- **Honest.** "Not sure about" is the most useful part. Name the file, and what could be wrong.
- **No secrets** in the text, in output that you paste, or in screenshots.

## Draft or ready

Open a **draft** as long as one of these is true:

- The work is not finished, or a point under "Done when" in the ticket is open.
- `mise run check` or a check on GitHub fails.
- A question is open, and its answer could change the work. Write it under "Not sure about".

When none is true any more, mark it ready with `gh pr ready <number>`.
When one becomes true again, go back with `gh pr ready <number> --undo`.

A draft tells people that they do not need to read it yet. Its ticket stays in In Progress, and CodeRabbit skips it.

## For agents

`gh pr create --body` and `--fill` skip the template.
So read the template, write the filled-in text to a file in `.scratch/plans/`, and pass that file:

```sh
gh pr create --title "tickets: test closing a zero ticket on web" --body-file <file>
```

Add `--draft` when it is [not ready](#draft-or-ready).

Before you open it, check that no `<!--` is left, and that the diff holds only what the ticket asks for.
When the work changes after a review, update the description too.

## Ask CodeRabbit for a review

CodeRabbit is not connected yet, see [services](setup/services.md).

It reviews a small public repo like this one only when someone asks.
When a person says "ask CodeRabbit for a review", that is the yes to post this comment:

```sh
gh pr comment <number> --body "@coderabbitai review"
```

- The comment holds only that line. CodeRabbit ignores it when other words are on the same line.
- `@coderabbitai review` looks at what is new since its last review. `@coderabbitai full review` looks at everything again.
- It allows only a few reviews per hour, so ask once, when the pull request is [ready](#draft-or-ready).
- Read the answer with `gh pr view <number> --comments`, and the comments on single lines with `gh api repos/{owner}/{repo}/pulls/<number>/comments`.
- Its comments are opinions, not orders. Check each one against the code. Then tell the person which you agree with and why, and change the code after a yes.

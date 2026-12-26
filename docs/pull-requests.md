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
- **Proof, not claims.** "`mise run check`: all 8 checks pass" helps. "Everything works" does not. Say what you did not run. What a test needs is under [evidence](#evidence).
- **What we learned** names the new facts and their pages, see [what you learn while working](writing-pages.md#what-you-learn-while-working). A check on GitHub fails when a part of the template is empty.
- **Honest.** "Not sure about" is the most useful part. Name the file, and what could be wrong.
- **No secrets** in the text, in output that you paste, or in screenshots.

## Evidence

It goes under "How I checked it".

| The work | Evidence |
| --- | --- |
| Docs, setup, skills | The result of `mise run check`, as text |
| A test of the app | Also the result of its runs, as text, and one screenshot of the last screen. A new coded test runs three times |
| A test that fails because of the app | Also the video and the trace of that run |

- **The test runner makes the evidence.** Do not click through the app again to record it, because that costs a lot of AI usage and proves less than the test.
- **Never commit evidence.** Upload the screenshot to the pull request, or link to the run that holds it.
- **Never show a username, a password, a PIN or an activation code.** The repo is public. A trace also stores what was typed, so start it after the sign-in.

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

## Does it need a review?

CodeRabbit reviews only a few pull requests per hour, so keep its reviews for changes that need one.
The agent that made the change decides, when the work is finished.

Read the whole diff first, with `git diff origin/main...HEAD`. Judge what is in it, not what you meant to do.
Ask for a review when one answer is yes:

| Question | Yes, for example |
| --- | --- |
| Could it reach a real salon, or send something to a real customer? | Another address or store, a new way to clean up data |
| Could it show a secret? | Signing in, logs, reports, screenshots |
| Could a test now pass although the app is wrong? | A new or changed check, a skipped test, a longer wait, another try |
| Does other work depend on code or settings that it changes? | Shared steps, scripts, GitHub Actions, the files that guard the repo |
| Does it change what an agent may do? | A rule in `AGENTS.md` about merging, secrets or stores |
| Are you unsure about one of these? | |

When every answer is no, the risk is low, and it needs no review. A clearer sentence or a new link are such changes.
A small diff is no reason to skip the review, because one changed line can make a test useless.

Write the decision under "How I checked it", with the reason:

- "Risk: low, only the wording of two pages. No review."
- "Risk: a shared step changed. CodeRabbit reviews it."

Without a review there is no approval of CodeRabbit, so the person who merges also approves.
A person can always ask for a review.

## Ask CodeRabbit for a review

CodeRabbit reviews the pull requests that [need it](#does-it-need-a-review), and [may approve them](decisions/coderabbit-approves.md). A person merges.
The agent that opened the pull request does this without asking first:

1. Read your whole change once more, like a reviewer would. Fix what you find, because a review is too scarce for simple mistakes.
2. When the pull request is [ready](#draft-or-ready) and the checks on GitHub are green, post this comment. It holds only that line:

   ```sh
   gh pr comment <number> --body "@coderabbitai review"
   ```

3. Wait for the answer. Read it with `gh pr view <number> --comments`, and the comments on single lines with `gh api repos/{owner}/{repo}/pulls/<number>/comments`.
4. Check each finding against the code and the ticket. They are opinions, not orders.
   - **It is right:** fix it. After the push, [close its thread](#close-a-fixed-finding).
   - **It is wrong:** answer in its thread with the reason. CodeRabbit closes the thread when it agrees. Never close this one yourself, so that a person can see it.
5. Push all fixes together, wait for green checks, and ask again. A pull request gets at most **three** reviews: one, one after the fixes, and one more when something is still open after that.

In the Claude desktop app, a developer can turn on **Auto-fix** for a pull request. A finding then wakes the session that made the change, as long as that session is open. Nobody has tried it here yet.

The free limit is small: two reviews used it up for about an hour.
When CodeRabbit answers "Review limit reached", wait for the time it names, then ask again. That does not count as a review.
Never write `@coderabbitai approve` or `@coderabbitai resolve`.

### Close a fixed finding

An open thread means that there is something left to do. So close it when the fix is pushed, and say in which commit:

1. List the open threads. The first value is the thread, the second is its first comment:

   ```sh
   gh api graphql -F owner=":owner" -F repo=":repo" -F number=<number> -f query='query($owner: String!, $repo: String!, $number: Int!) { repository(owner: $owner, name: $repo) { pullRequest(number: $number) { reviewThreads(first: 100) { nodes { id isResolved path comments(first: 1) { nodes { databaseId } } } } } } }' --jq '.data.repository.pullRequest.reviewThreads.nodes[] | select(.isResolved | not) | "\(.id) \(.comments.nodes[0].databaseId) \(.path)"'
   ```

2. Answer in the thread:

   ```sh
   gh api repos/{owner}/{repo}/pulls/<number>/comments/<comment>/replies -f body="Fixed in <commit>."
   ```

3. Close it:

   ```sh
   gh api graphql -f id=<thread> -f query='mutation($id: ID!) { resolveReviewThread(input: { threadId: $id }) { thread { isResolved } } }'
   ```

### When to call a person

Stop and call the person who gave you the ticket when one of these is true:

- All three reviews are used, and a finding is still open.
- You explained why a finding is wrong, CodeRabbit does not agree, and there is nothing else to fix.
- A finding would change the expected result of a test, a business rule, or something the ticket does not ask for.
- CodeRabbit does not approve although nothing is open. The change is too risky for it, or touches a file that guards the repo.
- There is no answer at all after 15 minutes.

In a chat, tell them there. Otherwise write one comment on the pull request that mentions them, such as `@name`.
Say what you need from them, which options they have, and which one you would take.
Set the pull request back to [draft](#draft-or-ready) when the work has to wait for the answer.

---
title: Working in the cloud
type: guide
---

# Working in the cloud

For everyone who wants to do a whole ticket without a computer of their own that is set up, from the ticket to the merge.
Two tools can do it: Devin, and the cloud sessions of Claude Code.

Devin has done one ticket this way, on 2026-12-27.
Nobody has tried Claude's cloud with this repo, so what this page says about it comes from [its documentation](https://code.claude.com/docs/en/cloud-environments), read on 2026-12-27.

## What works where

| Step | Devin | Claude's cloud |
| --- | --- | --- |
| Start | Assign the ticket in Linear, or write in its app | [claude.ai/code](https://claude.ai/code), the app on a phone, or `claude --cloud` |
| Create and change tickets | It has Linear built in. It moved its ticket by itself, and has not created one yet | With the Linear connector of the person's account |
| Our instructions and skills | Tried | The repo is cloned, so they are there |
| `mise run setup` and `mise run check` | Tried | Not tried. A setup script should end within 5 minutes, or it runs again for every session |
| Web tests | Tried | Not tried. The address of staging has to be allowed first |
| Android tests | Tried, with `POS-1` | Not known. The documentation says nothing about running an emulator. Let GitHub run them |
| Signed commits | Tried, see [Devin](devin.md#signed-commits) | Not tried |
| Open a pull request | Tried | Yes, but not with `gh pr`, see [below](#github-in-claudes-cloud) |
| Close findings with `mise run review:close` | Tried | **Does not work**, for the same reason |
| See the videos | In the report on GitHub, like everyone | The same |
| Merge after the yes of a person | Not tried | Not tried. `gh api` can do it, when a review tool has approved |

The safest way for both: the agent writes the test, opens a pull request, and GitHub runs it on every platform.
GitHub does that by itself when something in `apps/galaxy-access` or the workflow itself changed, except for pages.
For any other change, start the workflow "Tests" by hand on the branch.
That needs no login of staging in the cloud.

## Cost and limits

| | Devin, Pro plan | Claude's cloud |
| --- | --- | --- |
| Price | $20 a month | In every paid plan of Claude, no extra price for the computer |
| What uses it up | Mostly the text that the AI models read and write. A daily and a weekly quota | The same limits as Claude on your own computer. Two sessions at once use them twice as fast |
| When it is used up | It stops, or uses prepaid credit | It stops until the limit resets, unless the person bought extra usage |
| Computer | Not documented for this plan. Our Android tests run on it | About 4 processors, 16 GB of memory and 30 GB of disk |
| Without work | Sleeps after 5 minutes, and costs nothing then | Pauses after a few minutes. Files stay, until the computer is taken away after a longer time |
| Longest command | No limit that we know | 10 minutes, longer ones run in the background |
| One ticket | One case on web and Android used up to 14% of a week, or more, because the quota was reset in between | Not known |

## What to connect

Connect only what a ticket needs, because each connection gives the agent more to read, and more that can go wrong.

| Service | Devin | Claude's cloud | Needed? |
| --- | --- | --- | --- |
| GitHub | Its own app, for this repo only | The login or the app of Claude, for this repo only | **Yes** |
| Linear | Built in, for this team only | The connector of the person's Claude account. It is the same one as on their computer | **Yes** |
| Google Sheets, with the test cases of the owner | A plugin, "Google Drive, Docs, Sheets & Slides" | The connector of the person's account | **Only to write tickets from the sheet.** The one who writes a ticket copies the case into it, so nobody needs the sheet to do the ticket |
| Library docs, web search | Built in | Built in, and the pages it reads must be allowed in the environment | No |
| CodeRabbit, Kodus | They answer on GitHub, nothing to connect | The same | No |

The connectors of Claude belong to the account, not to a computer.
So whoever connected Linear and Google Sheets once has them in the cloud and on every new computer too.
In Claude, switch off the other connectors when you start a session, because each one takes space from the ticket.

## Secrets

| Where | What it needs | Why |
| --- | --- | --- |
| GitHub Actions | `FNOX_AGE_KEY`, for the list `github` in `fnox.toml` | It runs the tests |
| Devin | `FNOX_AGE_KEY`, for everything | It runs tests itself, and signs its commits |
| Claude's cloud | **Nothing to start with** | GitHub runs the tests |

Claude's cloud has "network secrets", which the session never sees.
They fit an API key, but not `fnox`, and not a login that is typed into a page.
An environment variable works for `fnox`, but every command of the session can read it.
So do not put a key of `fnox` there.
Even the list `github` opens the admin login of the portal, which can change every store on staging.
When somebody needs web tests there, first make a third list in `fnox.toml` with only the three values of the web login, and a key that opens only this list.

`fnox` stays the one place for secrets, also in the cloud.
Each cloud gets one key, and no list of passwords that somebody has to keep up to date.

## GitHub in Claude's cloud

All traffic to GitHub goes through a proxy that holds the login.
It blocks a part of GitHub called GraphQL, also with an own token.
`gh pr` and `gh issue` need it, and so do our `review:ask`, `review:show` and `review:close`.

- Claude has built-in tools there to open pull requests, read them and comment.
- `gh api repos/...` works for everything that GitHub offers in its other interface, REST. A merge is one of these.
- GitHub can close a thread only through GraphQL. So a person closes it, or an agent somewhere else.

## Set up Claude's cloud

Not built yet: nobody has done these steps.

1. **Person:** open [claude.ai/code](https://claude.ai/code), connect GitHub, and give it only this repo.
2. **Person:** see that Linear is connected under the connectors of the account, and Google Sheets when you write tickets.
3. **Together:** make an environment `andromeda`. Network access: **Limited**, with package managers, and `mise.jdx.dev` and `mise-versions.jdx.dev` as extra addresses. It needs no environment variables.
4. **Person:** paste this as its setup script. mise comes from npm, which is allowed there already. The agent installs the rest in the session, so that we see what fails:

   ```sh
   #!/bin/bash
   npm install -g @jdxcode/mise
   ```

5. **Agent in the cloud:** run `mise trust` and `mise run setup`, and see if they work. mise takes most tools from GitHub pages of other repos, and the proxy lets only our own repo through for some requests. Then run `mise run check`, and look for `/dev/kvm`, which an emulator needs.
6. **Agent in the cloud:** do one small ticket up to the pull request. Open `.agents/skills/tickets-claim/SKILL.md` as a file, because Claude finds our skills by name only when `mise run setup` ran before the session started. Check that its commits are **Verified**.
7. Write down here what worked.

Leave **auto-fix** off, because it answers comments with the account of the person.

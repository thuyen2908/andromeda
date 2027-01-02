---
title: Working in the cloud
type: guide
---

# Working in the cloud

For everyone who wants to do a whole ticket without a computer of their own that is set up, from the ticket to the merge.
Two tools can do it: Devin, and the cloud sessions of Claude Code.

Devin has done one ticket this way, on 2026-12-27.
Claude's cloud did its first ticket on the same day, a small one of the label `repo:setup`, up to a [draft](https://github.com/thuyen2908/andromeda/pull/44).
What this page says about its limits and prices comes from [its documentation](https://code.claude.com/docs/en/cloud-environments).

## What works where

| Step | Devin | Claude's cloud |
| --- | --- | --- |
| Start | Add a [label](../workflow.md#which-agent-in-devin) to the ticket in Linear, or write in its app | [claude.ai/code](https://claude.ai/code), the app on a phone, or `claude --cloud` |
| Create and change tickets | It has Linear built in. It moved its ticket by itself, and has not created one yet | With the Linear connector of the person's account. It took its ticket by itself, and has not created one yet |
| Our instructions and skills | Tried | The repo is cloned, so they are there |
| `mise run setup` and `mise run check` | Tried | Tried. Setup takes about 10 seconds, and the check about 6. A setup script should end within 5 minutes, or it runs again for every session |
| Web tests | Tried | Tried. Both tests passed in under a minute |
| AI tests of the web | Not tried | Tried. The only one passed in 40 seconds |
| Android tests | Tried, with `POS-1` | Tried, without an emulator: [Android in a browser tab](#wasmdroid-an-android-in-a-browser-tab). The proof is still the run on GitHub |
| Signed commits | Tried, see [Devin](devin.md#signed-commits) | Tried. They are Verified without any setup |
| Open a pull request | Tried | Tried, but not with `gh pr`, see [below](#github-in-claudes-cloud) |
| Ask for a review, read and close findings, with our `review:` commands | Tried | Tried. Closing takes [one more step](#github-in-claudes-cloud) |
| See the videos | In the report on GitHub, like everyone | The same |
| Merge after the yes of a person, one for each pull request | Allowed by the owner since 2026-12-28, not tried. When GitHub still asks for an approval, it calls the person | Tried. It needs [its own command](#merge-from-claudes-cloud) |

An agent runs the tests it changed before it pushes, also in the cloud.
When a platform does not work there, such as Android in Claude's cloud, it opens a **draft**, waits for the run on GitHub, and reads the result with `mise run evidence:download`.
It marks the pull request as ready only when that run is green.
GitHub does that by itself when something in `apps/galaxy-access` or the workflow itself changed, except for pages.
For any other change, start the workflow "Tests" by hand on the branch.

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
| Library docs, web search | Built in | Built in, and the pages it reads must be allowed in the environment | No |
| CodeRabbit, Kodus | They answer on GitHub, nothing to connect | The same | No |

The connectors of Claude belong to the account, not to a computer.
So whoever connected Linear once has it in the cloud and on every new computer too.
In Claude, switch off the other connectors when you start a session, because each one takes space from the ticket.

## Secrets

| Where | What it needs | Why |
| --- | --- | --- |
| GitHub Actions | `FNOX_AGE_KEY`, for the lists `github` and `agents` in `fnox.toml` | It runs the tests |
| Devin | `FNOX_AGE_KEY`, for everything | It runs tests itself, and signs its commits |
| Claude's cloud | `FNOX_AGE_KEY`, for the lists `github` and `agents` | It runs web tests and AI tests before it pushes |

Claude's cloud has "network secrets", which the session never sees.
They fit an API key, but not `fnox`, and not a login that is typed into a page.
An environment variable works for `fnox`, but every command of the session can read it.
So never put another key there than the one named `claude-cloud`.
It opens everything that a test needs, also the login of the portal, which can switch to every store on staging, and the key for the AI model, which has a spending limit.
The owner accepted that on 2026-12-31, so that a session there can do the same as Devin or an own computer.
It does not open the key that signs Devin's commits.
Keep the environment personal, because everyone who can use it can read the key.

`fnox` stays the one place for secrets, also in the cloud.
Each cloud gets one key, and no list of passwords that somebody has to keep up to date.

## GitHub in Claude's cloud

All traffic to GitHub goes through a proxy that holds the login.
It blocks a part of GitHub called GraphQL, also with an own token.
`gh pr` and `gh issue` need it, so they do not work there.

- `gh api repos/...` works for everything that GitHub offers in its other interface, REST. The first ticket opened its pull request with it.
- For the rest, the proxy has paths of its own, under `repos/<owner>/<repo>/pulls/<number>/ccr/`: `review_threads`, `comments/<id>/resolve`, `ready_for_review` and `convert_to_draft`. The documentation of Claude does not name them. A session told us, because they are in its instructions.
- `mise run review:ask`, `review:show` and `review:close` use REST and these paths, so the steps in [pull requests](../pull-requests.md#ask-for-a-review) are the same there.
- `review:close` answers in the threads, and then prints a command for each one. Run them as they are, one by one. Claude's instructions want each one written out in full, so that a script does not hide it.
- `review:ask` waits longer than the 10 minutes that a command may take there, so run it in the background.

### Merge from Claude's cloud

> [!WARNING]
> The session has the admin rights of the person.
> The rules of `main` let an admin pass, so this merge can skip a missing approval, a red check or an open thread, and nobody gets a warning.

So wait for the [yes of a person](../pull-requests.md#merge) first, and write the text of the description into a file, so that [no agent stands in the history](../pull-requests.md#merge).
Then look and merge in one command, because a new finding can come at any time.
It merges only when GitHub says that nothing is missing, and only the commit that you checked:

```sh
pr=repos/thuyen2908/andromeda/pulls/<number>
state=$(gh api $pr --jq '"\(.mergeable_state) \(.head.sha)"'); echo "$state"
[ "$state" = "clean <full commit>" ] && gh api -X PUT $pr/merge -f merge_method=squash -f sha=<full commit> -f commit_title="<title> (#<number>)" -F commit_message=@<file>
```

- `clean`: the rules of GitHub are met. It does not know which reviews the [risk](../pull-requests.md#how-risky-is-it) needs, so look at that yourself before you ask for the yes.
- `unknown`: GitHub is still looking. Run it again after a few seconds.
- Anything else, such as `blocked` or `unstable`: find out what is missing. When it is only the approval, ask the person to merge on their computer.

## Set up Claude's cloud

Done on 2026-12-27.
Follow these steps again for another account.

1. **Person:** open [claude.ai/code](https://claude.ai/code), connect GitHub, and give it only this repo.
2. **Person:** see that Linear is connected under the connectors of the account.
3. **Together:** make an environment `andromeda`. Network access: **Limited**, with package managers, and these extra hosts: `mise.jdx.dev`, `mise-versions.jdx.dev` and `mise-java.jdx.dev` for mise, `ppa.launchpadcontent.net` and `api.launchpad.net` for Git and its signing key, `cdn.playwright.dev` for the browser of the tests, `openrouter.ai` for the AI tests, `andromeda-pool.thylia.workers.dev` for the [people and POS profiles](../decisions/tests-at-the-same-time.md) that tests borrow, GitHub's own hosts for the logs and videos of a run, and the hosts of the web app. See [below](#hosts-to-allow) for the last two.
4. **Person:** paste this as its setup script. mise comes from npm, which is allowed there already. Our git hooks need Git 2.54, and Ubuntu 24.04 has 2.43. Without them, nothing looks for secrets before a commit. A test of `mise run check` needs `ssh-keygen`, which is in `openssh-client`:

   ```sh
   #!/bin/bash
   npm install -g @jdxcode/mise
   add-apt-repository -y ppa:git-core/ppa
   apt-get install -y git openssh-client
   ```

5. **Person:** add the environment variable `FNOX_AGE_KEY` with the private key `claude-cloud`. An agent never types it.
6. **Agent in the cloud:** run `mise trust` and `mise run setup`, then `mise run check` and `mise run test:web`, and `mise run test:web-ai` when [a case has an AI tag](../decisions/ai-tests.md#where-they-run). All of them should pass. When setup cannot get `java`, the host `mise-java.jdx.dev` is missing.
7. **Agent in the cloud:** do one small ticket up to the pull request. Open `.agents/skills/tickets-claim/SKILL.md` as a file, because Claude finds our skills by name only when `mise run setup` ran before the session started. Check that its commits are **Verified**.
8. Write down here what is different from this page.

### Let it watch GitHub

A session can watch its pull request, and wake up when a check on GitHub fails.
Claude calls this [auto-fix](https://code.claude.com/docs/en/claude-code-on-the-web#auto-fix-pull-requests).
Nobody has tried it here yet.

Use it when a change made in Claude's cloud also touches Android, because only GitHub can test that part.
The agent starts this itself for a ticket that runs on Android and is done here anyway, because [tickets-claim](../../.agents/skills/tickets-claim/SKILL.md) says so.
For any other pull request, or when it forgets, write in the session:

```text
Watch this pull request and fix failed checks. Do not answer review comments.
```

The second sentence matters, because it would answer with the account of the person.

For each failed run, the agent gets the evidence with `mise run evidence:download`, fixes the cause and pushes.
After two failed fixes of the same test it stops and asks.
Each try takes one more Android run on GitHub, about 5 minutes.
So a ticket that is mostly about Android still belongs to Devin.

### Hosts to allow

GitHub keeps the logs and videos of a run on 140 hosts of Microsoft.
Claude's cloud refused an environment with all of them by name, and took one with 10 hosts, on 2026-12-28.
So allow `*.blob.core.windows.net`.
It also allows files of strangers on the same service, but that is still far less than **Full** network access.
Do not choose Full: with it, a bad package or a text that tricks the agent could send what the session can read to any address.

The web app does not only talk to its own address.
The server, the live updates and the sign-in have other hosts, and Claude's cloud blocks each one that is not on its list.
When a web test there ends with "no answer" in its notes, a host is probably missing.

These names are addresses of staging, so they are not on this page.
To collect them again, let an agent on your computer log the host of every request in `apps/galaxy-access/web/watch.ts` for one run into a file in `.scratch/`, and undo that change.
The hosts of Google are allowed already.
The app also asks for `js.stripe.com`, which is no secret.
It belongs to the payments, and we have no test for them yet.

### No Android in Claude's cloud

An emulator needs `/dev/kvm`, and the computer there does not have it.
Its kernel starts with that part switched off, and only Anthropic can change this.
Android in a container does not work either, because the kernel has no binder.
A session found this on 2026-12-27.
To look again later, `ls -l /dev/kvm` is enough.

What we found on 2026-12-30, the best first:

| Way | What it gives | Price | State |
| --- | --- | --- | --- |
| Start the run "Tests" on the own branch, with only the changed case and the platform android | A real emulator on GitHub, with video. About 5 to 10 minutes for each try | Free, because the repo is public | Works today, see [run only some cases](../decisions/where-tests-run.md#run-only-some-cases) |
| Devin | An emulator that the agent sees and touches | In its plan | Works today |
| [Remote Control](https://code.claude.com/docs/en/remote-control) of Claude Code | The session runs on a computer at home, with its emulator, and a phone or browser steers it. That computer has to stay on | In the plan of Claude | Not tried |
| A workflow that opens a screen on GitHub and sends back its picture and its elements | The agent can look at the app before it writes a step | Free | Not built yet |
| [wasmdroid](#wasmdroid-an-android-in-a-browser-tab) | A real Android 17 inside a browser tab, without `/dev/kvm` and without binder. Our own tests run in it | Free, MIT license | **Works.** Every Android command there starts it by itself |
| A rented virtual phone that speaks MCP, such as [Mobilebox](https://mobilebox.dev/blog/cloud-android-for-ai-agents-compared) or [Phonebox](https://phonebox.dev/guides/android-mcp-server) | The agent installs our `.apk` there, sees the screen, taps and types, over a normal web connection. Good to look around and to write a step. Our own Android tests need `adb`, so they still run on GitHub. That company sees our test store, and the phone needs a POS profile | About $0.01 to $0.06 a minute | Not tried. The numbers are their own |
| [Self-hosted environments](https://code.claude.com/docs/en/self-hosted-environments) of Claude | A cloud session on our own Linux computer with `/dev/kvm` | Only in the Team and Enterprise plans | Not possible with a personal plan |

Codex in the cloud has no `/dev/kvm` either, as [this list](https://phonebox.dev/guides/android-emulator-in-cloud-sandboxes) shows.

### wasmdroid, an Android in a browser tab

Only for Claude's cloud.
GitHub, Devin and own computers have a real emulator, so they never use it.

The owner decided on 2026-12-31 that an agent there uses both:

1. **wasmdroid, while you work.** Look at the app, and run the case that you change, before you push.
2. **The run on GitHub, as the proof.** Only a green Android run there makes a change ready, because wasmdroid is only some weeks old and has another Android version than the emulator there.

The commands are the same as everywhere: `mise run test:android --only LOG-1` for a case, and `mise run android:open` to look at the app.
In Claude's cloud, they start this phone by themselves.
The code is in `apps/galaxy-access/mobile/browser-phone`.
To try it on another computer, set `ANDROID_PHONE=browser`.

| Tried in Claude's cloud on 2026-12-31 | Time |
| --- | --- |
| Download, 1.3 GB, once in each new session | 32 seconds |
| The phone is ready | 21 seconds |
| Our app is installed and open | 74 seconds more |
| APT-7, which is a part of APT-1 now, with the look-up of the time zone and the activation | 5 minutes, and it passed |

So it takes about as long as a run on GitHub, but the agent sees the screen, and it does not have to push first.
A command there may take 10 minutes, so run more than one or two cases in the background.

How it works, and what to know when it fails:

- **`adb` needs a bridge.** Nothing can call into the phone, so the phone calls out: `nc` in its root terminal connects its `adbd` with a small server on the computer.
- **`adb` is never admin there.** Cases with [switches of the store](../writing-tests.md#switches-of-the-store) need that, so the root terminal also starts a small shell that only programs inside the phone reach. Tried on a Mac on 2027-01-01, not yet in the cloud.
- **Android waits for Google.** It asks Google whether it is online, and lets no program out before the answer. The proxy of Claude's cloud blocks Google, so we switch this question off in the phone.
- **The phone reaches only the hosts on the list of the environment**, through the same proxy. When the app says that it is offline, a host is probably missing.
- **It cannot reach our own network.** The server refuses addresses that are not on the internet.
- **The browser has a profile on disk.** In a private window the phone has too little space, and its disk turns read-only.
- **We turn the phone**, because our app needs a wide screen. The browser still draws it upright, so the app lies on its side there. Pictures through `adb` are right.
- **Never use the website of wasmdroid.** It asks for a captcha before it gives out the phone, and an agent must not pass one. We take its release for the own computer, with fixed checksums.
- **`adb` comes from Ubuntu.** The command installs it when it is missing.

## What else is different from a session on your computer

The emulator is the biggest difference, but not the only one:

| | On your computer | In Claude's cloud |
| --- | --- | --- |
| Own settings, skills and memory | There | Only what is in this repo |
| Secrets | Everything that your key opens | Everything that a test needs, see [secrets](#secrets) |
| Browser with your sign-ins | There | No |
| Internet | Open | Only the hosts of the environment |
| GitHub | `gh` | [Without GraphQL](#github-in-claudes-cloud), and no pushes of tags |
| Windows and iOS | On such a computer | Never, it is Linux |
| Commands | As long as they need | 10 minutes, longer ones in the background |
| When the laptop sleeps | It stops | It goes on. This is why we use it |

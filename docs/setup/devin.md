---
title: Setting up Devin
type: guide
---

# Setting up Devin

Followed on 2026-12-26 and 2026-12-27.
Devin did its first ticket on 2026-12-27, on web and Android.

Devin is an AI developer with its own computer in the cloud.
One conversation with it is a **session**.
Its **blueprint** is the file that prepares that computer, and ours is `.devin/blueprint.yaml`.
One account needs only one **workspace**, also for several GitHub accounts. A second workspace is billed on its own.

1. **Person:** sign up at [app.devin.ai](https://app.devin.ai) and choose the Pro plan, for one person. The link with Linear needs it.
2. **Person:** in **Settings, Connections**, connect GitHub for this repo only, and Linear for this team only. Then choose **Link user profile** on the page of Linear. On the page of GitHub, open the connection and set **Automation scope** to **All connected repos**, or the [labels](#labels-that-start-devin) cannot work.
3. **Agent:** set the [settings](#settings).
4. **Agent:** on the **Customize** page, create the skill `andromeda-ticket` for everyone, with one line: "Work in the repo thuyen2908/andromeda. Read its AGENTS.md, then follow the skill .agents/skills/tickets-claim/SKILL.md for this ticket." Linear cannot choose a skill from a repo, so this one points to ours.
5. **Agent:** in **Settings, Connections, Linear**, add that skill and make it the default. Without it, Devin only writes a plan.
6. **Agent:** in **Settings, Environment**, add this repo. Devin finds the blueprint on `main` by itself. Check that the source is **GitHub**, not **Database**, and that the build is green. After a later change of the file, choose **Sync** there.
7. **Together:** let Devin [sign its commits](#signed-commits), because `main` accepts no others.
8. **Person:** give Devin its own private key for the secrets.
9. **Agent:** make the [labels that start Devin](#labels-that-start-devin).
10. **Together:** give one small ticket the label `devin:lite`. Check that it works on a branch, runs `mise run check`, opens a pull request whose commits are **Verified**, and does not merge. The session must not show the warning "Pull commands failed".

## Settings

The rest stays as Devin sets it.

| Page | Setting | Why |
| --- | --- | --- |
| General | Allow training: off | Our data is not used to train models |
| Devin | Native deployments, Local Hands: off | Devin does not put anything on the internet, and does not use a person's computer |
| Devin | Memory: off | What Devin should know is in the repo. Notes from other repos of the account must not end up here |
| Devin | Batch limit: 3 | Devin asks before it starts more sessions at once |
| Devin | Open pull requests as drafts: on | See [draft or ready](../pull-requests.md#draft-or-ready) |
| Devin | Restrict pull request comments: on | The repo is public, and a stranger's comment must not give Devin work |
| Devin | Session details in pull requests: off | The description becomes the commit message |
| Devin | Responding to bots: only `coderabbitai[bot]` and `kody-ai[bot]` | Devin sees the findings of CodeRabbit and Kodus, and never talks to another bot |
| Devin | Pull request author: Devin | The owner can approve it, because nobody can approve their own |
| Review | Let Devin Review edit the description: off | Same reason as above. Other [tools](../pull-requests.md#ask-for-a-review) review our pull requests |
| Preferences | Auto-approve child sessions, workflows and actions: off | Devin asks before it spends more or changes a setting |
| Preferences | Pre-approve testing: off | Our tests make the [evidence](../pull-requests.md#evidence) |

## Labels that start Devin

Set up and tried on 2027-01-02.
Devin chooses its agent before it reads the ticket, so the line "Preferred model to implement" cannot do it.
Assigning a ticket starts the agent that Devin uses for Linear.
On 2027-01-01 that was Fusion, twice.
Only an **automation** can start another one, so there are three, and each waits for [its label](../workflow.md#which-agent-in-devin).

- **In Linear:** the labels `devin:lite`, `devin:normal` and `devin:fusion` are in the group **Start Devin**, where a ticket can have only one at a time.
- **In Devin:** under **Automations**, one for each label. To add another one, open the menu of an old one, choose **Duplicate**, and change its name, label and mode.

| Setting | Value | Why |
| --- | --- | --- |
| Trigger | Linear, Label added, team Andromeda, the label | It starts only when somebody adds the label, and not for tickets that have it already |
| Mode | The agent of the label | |
| Run as | Creator | The [commits](#signed-commits) belong to the owner, as before |
| Instructions | The same line as in the skill `andromeda-ticket`, see step 4 | |
| Advanced, Auto-start child sessions | Off. It is on by default | Devin asks before it spends more |
| Advanced, Shared scratchpad | Off. It is on by default, and shows only after the first save | The same reason as for the [memory](#settings) |
| Advanced, Network policy | On, with [a list of hosts](#hosts-that-devin-may-reach) | The owner chose the list on 2027-01-02, and not full access |

In the trial, Devin Lite started a few seconds after the label.
Its last message also becomes a comment on the ticket.

### Two sessions for one ticket

When a label has started Devin, nobody may assign the ticket to Devin as well, and Devin may not do it itself.
Linear calls this "delegate", and it starts a new session, also when Devin does it.
This happened twice on 2027-01-01, because the skill [tickets-claim](../../.agents/skills/tickets-claim/SKILL.md) told Devin to assign the ticket to itself.
In the trial, AND-53, and in AND-46, the second session started 2 seconds later.
In AND-46, both sessions built the same tests, and both wrote data into our test store.

So Devin assigns the ticket to the person who added the label, and moves it to In Progress.
In Linear, a person is the "assignee" and an agent is the "delegate", and [only a delegate or a mention starts a session](https://linear.app/developers/agent-interaction).
Neither Linear nor Devin has a setting that turns this off, as far as we found on 2027-01-02.
When there are two sessions anyway, keep the one that the label started, and stop the other one.

### Git fails with 403

A session that a label had started could not use git: "git-manager.devin.ai ... The requested URL returned error: 403".
Devin could still read the repo with `gh`, but not fetch.
The reason was **Automation scope**, in Settings, Connections, GitHub, on the page of the connection.
It is **Private repos only** by default, and our repo is public.
The owner changed it to **All connected repos** on 2027-01-02, and `git fetch` worked in the same session a minute later.
The documentation of Devin names this setting only for automations that start from GitHub.

> [!WARNING]
> With this setting, Devin can also start from what happens in a public repo, such as a comment of a stranger.
> Ours start only from a label in Linear.
> So do not add an automation that starts from GitHub without asking the owner.

### Hosts that Devin may reach

Devin can read our secrets.
With full access, a bad package or a text that tricks the agent could send them to any address.
So the three automations have the same list, which is close to the one of [Claude's cloud](cloud.md#hosts-to-allow):

- **GitHub, with its logs and videos:** `github.com`, `*.github.com`, `*.githubusercontent.com`, `*.blob.core.windows.net`
- **Packages and tools:** `registry.npmjs.org`, `nodejs.org`, `conda.anaconda.org`, `mise.jdx.dev`, `mise-versions.jdx.dev`, `mise-java.jdx.dev`, `cdn.playwright.dev`, and `storage.googleapis.com`, where Playwright sends the download of its browser
- **Tests:** `openrouter.ai` for AI, and `andromeda-pool.thylia.workers.dev` for the [people and POS profiles](../decisions/tests-at-the-same-time.md) that they borrow
- **Google:** `identitytoolkit.googleapis.com`, `securetoken.googleapis.com` and `firestore.googleapis.com` for the sign-in and the data of the app, `www.google.com` and `connectivitycheck.gstatic.com` for the question of Android whether it is online
- **Staging:** the hosts of the web app, and the one of the portal. They are secret, so they are not on this page

Two hosts stay a risk: everyone can rent space on `*.blob.core.windows.net` and `storage.googleapis.com`, so a bad package could send our secrets there too.
The owner allowed the second one on 2027-01-02, because without it Devin cannot download the browser for the web tests.
It can go again when the [blueprint](../../.devin/blueprint.yaml) puts that browser on Devin's computer.

A `*` stands for any text, also with dots.
When a host is missing, Devin asks for it, and a yes counts only for that session.
So add a host that it needs every time to all three automations.
The list counts only for sessions that a label starts.

On 2027-01-02, the web app and the portal worked in a browser that could reach nothing outside this list.
Nobody has run our tests in Devin with it yet.

### The API

The default agent for the **API** is Fusion, and not Normal.
So whoever starts a session there names the agent.

## Signed commits

Tried on 2026-12-27: all commits of Devin's first pull request were Verified.
In the **Preferences** of the person who starts Devin, "Git commit author" is "You only", and "Git commit email" is the private address of GitHub.
When it is empty, Devin may use the real address, which is then public.

Devin opens its pull requests with its own app, and its commits carry the name of the owner of the repo, who asked for this on 2026-12-27.
It signs them with a key of its own, which is in the GitHub account of the owner.
So we can remove Devin's key without touching any other.

The private key is `DEVIN_SIGNING_KEY` in `fnox.toml`.
The [blueprint](../../.devin/blueprint.yaml) opens it for each signature and deletes it again, because Devin saves its computer as an image.

To replace the key:

1. **Agent on your computer:** set `GNUPGHOME` to a new temporary folder. Without it, GPG keeps the private key in your own key folder. Then make a key without a passphrase for the private email of the owner: `gpg --quick-generate-key "Devin (<account>) <email>" ed25519 sign never`.
2. **Agent on your computer:** put it into `fnox.toml` without printing it: `gpg --armor --export-secret-keys <fingerprint> | fnox set DEVIN_SIGNING_KEY --base64-encode`. Save the public part for the next step with `gpg --armor --export <fingerprint>`. Then run `gpg --delete-secret-keys <fingerprint>`, and delete the folder.
3. **Person:** add the public part to the account of the owner, in **Settings, SSH and GPG keys**. Keep the old key there, or its commits lose the mark **Verified**.
4. **Agent on your computer:** change the fingerprint in the blueprint, and choose **Sync** in Devin after the merge.

## Archive after a merge

Devin has no setting for this, so [a workflow](../../.github/workflows/archive-devin-sessions.yml) does it after every merge.
It archives the session that made the pull request, unless another pull request of that session is still open.
An archived session can still be read.

It needs a key for Devin's API, which can also start sessions and so use up the quota.
So the key is only in the GitHub environment `devin`, which works only on `main`.
It is not in `fnox.toml`, because a pull request could get at it there.

1. **Agent:** make the environment `devin` in the repo on GitHub, and allow only the branch `main` in its deployment branches. Without that rule, every branch could read the key.
2. **Person:** in Devin, open Settings > Devin API > Service users > Provision service user. Name `github-archive`, role **Member**, expiration **Never**. Devin shows the key once.
3. **Person:** put it into the secret `DEVIN_API_KEY` of the environment `devin`, in the settings of the repo on GitHub.
4. **Agent:** put the workspace ID from the same page of Devin into the variable `DEVIN_ORG_ID` of this environment.

When the workflow fails with 403, the key is gone or wrong, or its role may not archive sessions.
Devin answers the same for all three.

## Cost

- The plan has a daily and a weekly limit. Leave automatic top-up off in **Usage & Limits**, and Devin pauses at the limit and costs nothing extra.
- Most of the cost is the AI, not the computer. So [choose the right agent](../workflow.md#which-agent-in-devin), and keep one ticket per session.
- A sleeping session costs nothing. Devin sleeps after about five minutes without work.

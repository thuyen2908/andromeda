---
title: Setting up Devin
type: guide
---

# Setting up Devin

Followed on 2026-12-26 up to step 6.
Nobody has assigned a ticket to Devin yet, so that part is not proven.
Correct these lines when more is done.

Devin is an AI developer with its own computer in the cloud.
One conversation with it is a **session**.
Its **blueprint** is the file that prepares that computer, and ours is `.devin/blueprint.yaml`.
One account needs only one **workspace**, also for several GitHub accounts. A second workspace is billed on its own.

1. **Person:** sign up at [app.devin.ai](https://app.devin.ai) and choose the Pro plan, for one person. The link with Linear needs it.
2. **Person:** in **Settings, Connections**, connect GitHub for this repo only, and Linear for this team only. Then choose **Link user profile** on the page of Linear.
3. **Agent:** set the [settings](#settings).
4. **Agent:** on the **Customize** page, create the skill `andromeda-ticket` for everyone, with one line: "Work in the repo thuyen2908/andromeda. Read its AGENTS.md, then follow the skill .agents/skills/tickets-claim/SKILL.md for this ticket." Linear cannot choose a skill from a repo, so this one points to ours.
5. **Agent:** in **Settings, Connections, Linear**, add that skill and make it the default. Without it, Devin only writes a plan.
6. **Agent:** in **Settings, Environment**, add this repo. Devin finds the blueprint on `main` by itself. Check that the source is **GitHub**, not **Database**, and that the build is green. After a later change of the file, choose **Sync** there.
7. **Together:** let Devin [sign its commits](#signed-commits), because `main` accepts no others.
8. **Person:** give Devin its own private key for the secrets, when they are set up.
9. **Together:** assign one small ticket to Devin. Check that it works on a branch, runs `mise run check`, opens a pull request whose commits are **Verified**, and does not merge.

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

## Signed commits

Devin signs with a key of its own, and commits as the GitHub account `thylia-bot`.
All our bots can share this account, and each gets its own key there, so that we can remove one bot without stopping the others.
For Devin, the account only proves who made a commit.
Devin pushes and opens pull requests with its own app.

The private key is `DEVIN_SIGNING_KEY` in `fnox.toml`.
The [blueprint](../../.devin/blueprint.yaml) opens it for each signature and deletes it again, because Devin saves its computer as an image.

To replace the key, or to add one for another bot:

1. **Agent:** set `GNUPGHOME` to a new temporary folder. Without it, GPG keeps the private key in your own key folder. Then make a key without a passphrase for the private email of `thylia-bot`: `gpg --quick-generate-key "<bot> (thylia-bot) <email>" ed25519 sign never`.
2. **Agent:** put it into `fnox.toml` without printing it: `gpg --armor --export-secret-keys <fingerprint> | fnox set <NAME> --base64-encode`. The name is `DEVIN_SIGNING_KEY` for Devin, and a new one for another bot. Then run `gpg --delete-secret-keys <fingerprint>`, and delete the folder.
3. **Together:** sign in as `thylia-bot`, and add the public part in **Settings, SSH and GPG keys**. Keep the old key there, or its commits lose the mark **Verified**.
4. **Agent:** for Devin, change the fingerprint in the blueprint, and choose **Sync** in Devin after the merge. Another bot gets its own setup where it runs.

## Cost

- The plan has a daily and a weekly limit. Leave automatic top-up off in **Usage & Limits**, and Devin pauses at the limit and costs nothing extra.
- Most of the cost is the AI, not the computer. So [choose the right agent](../workflow.md#which-agent-in-devin), and keep one ticket per session.
- A sleeping session costs nothing. Devin sleeps after about five minutes without work.

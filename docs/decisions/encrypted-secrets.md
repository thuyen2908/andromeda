---
title: Secrets are encrypted in the repo
type: decision
date: 2026-12-23
---

# Secrets are encrypted in the repo

fnox keeps every secret in one committed file, encrypted.
Each developer, GitHub Actions, Devin and Claude's cloud has its own private key.
One change in git then reaches all of them.

`fnox.toml` has three lists of keys:

| List | Who can open the value | For |
| --- | --- | --- |
| `age`, used when nothing else is said | The owner and Devin | Everything that no test needs, such as the key that signs the commits of Devin |
| `github` | Everyone who works here, Devin, Claude's cloud and GitHub Actions | What a test needs: the addresses of the web app and the portal, the login of the merchant for the test store, the admin login of the portal, for activation codes and the time zone of the store, and the [phone number for messages](../writing-tests.md#tests-that-send-messages) |
| `agents` | The owner, Devin, Claude's cloud and GitHub Actions | What costs money: the key for the AI model. Other people use [their own](../onboarding.md#ai-tests) |

A pull request can change a test, and the packages it uses, before anyone has looked at it.
Then it runs on GitHub with the key of GitHub.
So a command takes only its own values, with `fnox exec --only <NAME>`, and that key opens nothing that no test there needs.
A new member gets only into the list `github`, since 2026-12-31.
The other two are not needed for any work here.

The admin login of the portal can change every store on staging, and an Android test needs it for an activation code.
Every run also reads the [time zone of the store](../../apps/galaxy-access/overview.md#settings-of-a-store) with it, and web cases [never get it](test-data-in-the-portal.md#what-every-case-needs).
The owner decided on 2026-12-27 that GitHub may have it: only people with access to this repo can start a run with secrets, tools review every pull request, new packages wait seven days, and staging has no real customers.
The key of Claude's cloud is an environment variable there, so every command of a session can read it.
Until 2026-12-31 it opened only the login of the merchant.
Then a session there could not look up the time zone, and could not run an AI test, so the owner gave it the lists `github` and `agents`: a session there should do the same as Devin.
What is left to protect us: the environment belongs to one person, it reaches only the hosts on its list, and the AI key has a spending limit.

A portal account for only our test store would be safer.
Use one when it can open the POS profiles, see [the portal](../../apps/galaxy-access/overview.md#galaxy-portal).

Test usernames, the PINs of technicians, and every address of staging count as secrets too.
With a public address, a stranger could flood staging with requests.
Store names, business rules and business words do not.

**`REPORT_<NAME ON GITHUB>` holds the email address of a person who may open [the reports](evidence-and-reports.md#who-may-open-it).**
The reviewer of a pull request sees who is added, and strangers do not see the address.
It is in the list `github`, because a workflow has to read it. So everyone with a key can read it too.

Two places still show some of them, and the owner accepted that on 2026-12-26: the history of this repo has the address of the portal, and anyone can look inside an `.apk` in our releases.

A run can show one too, and everybody can see the runs of a public repo. So the jobs in `tests.yml` do three things:

- `fnox ci-redact` hides our values in the log. It skips those that GitHub cannot open, and no test there has them.
- `fnox scan --values` searches the report and the evidence before the upload.
- The tests leave no trace as it is there, only [a cleaned and encrypted one](evidence-and-reports.md#the-trace-of-a-failed-web-case), and make no video or uncovered picture of the sign-in, see [what a failed test leaves](evidence-and-reports.md#what-a-failed-web-test-leaves).

An activation code changes with every run, so no search can know it.
The code that activates the app hides it in the log, and nothing takes a picture before the activation is done.

The history of a public repo cannot be taken back.
When a private key leaks, change the real passwords and keys, not only the encryption.

## No secret without a use

`mise run check` fails when a name in `fnox.toml` stands in no other file.
Then remove the entry, or say on a page what it is for, when the work that needs it has not started.

Removing an entry does not make its value safe, because the history of git keeps it.
So a real key also has to be revoked where it came from. An address or a list needs nothing more.

## Nothing readable gets in

| Check | Finds | When |
| --- | --- | --- |
| Betterleaks | Keys, tokens, and most lines that look like a password | Before each commit, and in `mise run check` |
| `fnox scan --values --staged` | The real values of our secrets, also usernames | Before each commit, for everyone who has a key |
| GitHub push protection | Keys and tokens of known services | On each push, see [setting up GitHub](../setup/github.md) |

> [!WARNING]
> None of them finds a PIN of 4 digits. Betterleaks missed it in our test, and fnox skips values under 8 characters.
> Write `<PIN: Freya>` instead of the number, and look for it in reviews.

When a line is a false alarm, change the example so that it does not look real.
Betterleaks took over from Gitleaks, which gets only security fixes now.

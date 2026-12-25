---
title: Secrets are encrypted in the repo
type: decision
date: 2026-12-23
---

# Secrets are encrypted in the repo

fnox keeps every secret in one committed file, encrypted.
Each developer, GitHub Actions and Devin has its own private key.
One change in git then reaches all of them.

Test usernames, and the PINs of technicians, count as secrets too.
Store names, business rules and business words do not.

The history of a public repo cannot be taken back.
When a private key leaks, change the real passwords and keys, not only the encryption.

## Nothing readable gets in

| Check | Finds | When |
| --- | --- | --- |
| Betterleaks | Keys, tokens, and most lines that look like a password | Before each commit, and in `mise run check` |
| `fnox scan --values --staged` | The real values of our secrets, also usernames | Before each commit, when fnox is set up |
| GitHub push protection | Keys and tokens of known services | On each push, see [setting up GitHub](../setup/github.md) |

> [!WARNING]
> None of them finds a PIN of 4 digits. Betterleaks missed it in our test, and fnox skips values under 8 characters.
> Until fnox is set up, a readable username is not found either.
> Write `<PIN: Freya>` instead of the number, and look for it in reviews.

When a line is a false alarm, change the example so that it does not look real.
Betterleaks took over from Gitleaks, which gets only security fixes now.

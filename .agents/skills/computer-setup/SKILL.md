---
name: computer-setup
description: Guides a person step by step through setting up a new or another computer for this repo, and finds an alternative for every tool that is missing or not allowed there. Use when someone has a fresh laptop, changes computers, works on a company laptop, or asks "help me set up this computer", "what do I need to install" or "I cannot install X here".
---

# Set up a computer

The goal is that the person can work here like on their other computer, or knows exactly what is different.
[Joining this repo](../../../docs/onboarding.md) has the checks and the commands.
This skill decides which of them this computer needs, and what to take when one is not possible.

## 1. Look first

Find out what you can without asking, and change nothing: the system and its version, the chip, free disk space, and which of these are there: `git`, `mise`, `gh`, `claude`, Android Studio, and a password manager.
When you run in the cloud or on another computer, say so, and ask the person to run the commands and paste the answers.

## 2. Ask what you cannot see

Ask these together, with your guess for each:

1. **Whose computer is it?** A company often forbids private projects, own tools or keys on its laptop. The person checks that with the company, not you. When it is not clear, suggest the cloud.
2. **Can you install programs**, with an administrator password?
3. **What do you want to do here?** Write tests for the web, also for Android, or mostly plan and review.
4. **Which password manager and which agent app** do you want to use? Name what you found.
5. **Do you have own settings for your agents**, such as dotfiles, and can you reach them from here?

## 3. Choose the smallest level that fits

| Level | What it needs | What works |
| --- | --- | --- |
| **Cloud** | A browser, and accounts for GitHub, Linear and a [cloud tool](../../../docs/setup/cloud.md) | Tickets, code, pull requests, reviews and web tests. Android runs in Devin or on GitHub |
| **Light** | Also Git, mise and an agent | All of that, and web tests here. Android runs on GitHub |
| **Full** | Also an Android emulator, about 20 GB and 16 GB of memory | Everything |

Say which level you suggest and why, and get a yes.
Someone can start with a lower one and go up later.

## 4. Find a way for each tool

Take the first one that is possible here.
"Tried" says if somebody used it with this repo.

| Need | Options, the best first | Tried |
| --- | --- | --- |
| Tools at the right version | mise. It needs no administrator, because it is one file in the home folder | Yes |
| | Without mise, work in the cloud. Installing every tool by hand at the version in `mise.toml` is possible, but nobody keeps it up to date | No |
| Private key for the secrets | The keychain of the system, with the [keychain provider](https://fnox.jdx.dev/providers/keychain) of fnox. No other app is needed. On Windows, see [onboarding](../../../docs/onboarding.md#the-private-key-on-windows) | On a Mac and Windows |
| | 1Password, see [onboarding](../../../docs/onboarding.md#the-private-key-in-1password). On Windows, it asks for every command | On a Mac and Windows |
| | Bitwarden, Proton Pass, KeePass and [others](https://fnox.jdx.dev/providers/overview.html) | No |
| | The file `age.txt`, only when the disk is encrypted | Yes |
| Passwords of the person | Any password manager. The repo needs none | Yes |
| Signed commits | An SSH key of this computer. 1Password and Bitwarden can hold it too | Yes |
| Agent | Claude Code: the desktop app, the terminal, or an editor | Desktop app |
| | Orca, Paseo and similar apps start Claude Code or Codex for you, so our instructions work there too. They also make worktrees: let only one of them do that | No |
| | Devin or Claude in the browser | Devin |
| Android emulator | Android Studio | On a Mac |
| | Only its [command line tools](https://developer.android.com/studio#command-line-tools-only), which are smaller | On Linux and Windows |
| | None: open a pull request, and GitHub runs the Android tests | Yes |
| Own settings for agents | The dotfiles of the person | Yes |
| | When they are not allowed here, ask for the three rules they miss most, and put them into the own instructions of the agent on this computer. Never into this repo | No |

When a tool is missing in this table, or an option fails, look on its official page and in recent sources.
Suggest one alternative with its price and what it cannot do.
After it works, add a line here in a pull request.

### What is special about each system

- **Mac with Apple silicon:** everything works.
- **Mac with an Intel chip:** `hk` and `agnix` have no ready file for it, so `mise install` stops. See [below](#a-mac-with-an-intel-chip). Homebrew also [stops supporting](https://brew.sh/2026/06/11/homebrew-6.0.0) these Macs in September 2027, so use it only for Git.
- **Windows:** use Git Bash, never WSL. Install the emulator first, and run `"${ANDROID_HOME:-$LOCALAPPDATA/Android/Sdk}/emulator/emulator" -accel-check` in Git Bash. When it says that WHPX is usable, nothing is missing. Otherwise it needs the Windows feature "Windows Hypervisor Platform", and only an administrator can switch it on. Without it, choose Light.
- **Linux:** the checks and tests run there on GitHub and in Devin, but nobody has worked on a Linux laptop yet.

### A Mac with an Intel chip

Nobody has done this on a real one yet, so correct it when you do.
On an M1 Mac in its Intel mode, both tools were built this way, `hk` in 12 minutes, and both work.
Suggest the cloud first.
When the person wants to work on that Mac anyway:

1. In the folder of the repo, make the file `mise.local.toml`, which git ignores. It skips the two tools:

   ```toml
   [settings]
   disable_tools = ["hk", "github:agent-sh/agnix"]
   ```

2. Build both from their source, at the versions in `mise.toml`. It takes a while, and needs the command line tools of Xcode:

   ```sh
   mise use -g rust
   mise x rust -- cargo install hk --version <version> --locked
   mise x rust -- cargo install agnix-cli --version <version> --locked
   ```

3. Run `mise run setup`, and see that a commit starts `hk`. **Without it, nothing looks for a password before a commit**, and this repo is public. If it does not run, do not commit from this computer.
4. Run `mise run check`. When `mise.toml` gets a new version of one of the two, build it again.
5. An emulator there needs a phone image for `x86_64`, like the one on GitHub.

## 5. Guide step by step

1. Show the plan as a short list: ready, to do, and left out on purpose.
2. Do one step at a time, in the order of the table in [onboarding](../../../docs/onboarding.md#steps). Say why it is needed, do it, and run its check before the next one.
3. The person signs in, pays, types passwords and creates keys. Never ask to see one.
4. Ask before you change a setting of the system or a file in the home folder, and show the line.
5. **The same person, with the key in 1Password?** Then nothing has to be copied and no pull request is needed, see [your own second computer](../../../docs/onboarding.md#your-own-second-computer).
6. **Otherwise never copy a private key from another computer.** Each computer gets its own key for commits and for secrets. A lost laptop can then be locked out alone.
7. When the person already has access on another computer, they can let the new key in from there, see [your key](../../../docs/onboarding.md#your-key-for-secrets).

## 6. Prove it

The computer is ready when these work, or are left out on purpose:

- `mise run check` passes.
- `mise run test:web` passes on staging.
- `mise run test:android` passes, for Full.
- A first commit on a branch has the mark **Verified** on GitHub.
- The agent can list the tickets.

End with a short list of what is different from the other computer, such as "Android tests run only on GitHub", and offer a small ticket.

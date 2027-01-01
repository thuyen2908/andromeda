---
name: computer-setup
description: Guides a person step by step through setting up a new or another computer for this repo, and finds an alternative for every tool that is missing or not allowed there. Use when someone has a fresh laptop, changes computers, works on a company laptop, or asks "help me set up this computer", "what do I need to install" or "I cannot install X here".
---

# Set up a computer

The goal is that coded tests and AI tests pass here, on every platform that has tests and that this computer can run.
Installed tools are not the goal.
A setup ends with [the proof](#6-prove-it), or the person knows exactly what is left out and why.
[Joining this repo](../../../docs/onboarding.md) has the checks and the commands.
This skill decides which of them this computer needs, and what to take when one is not possible.

## 1. Look first

Find out what you can without asking, and change nothing: the system and its version, the chip, the memory and how much of it is free, free disk space, and which of these are there: `git`, `mise`, `gh`, `claude`, Android Studio, and a password manager.
When you run in the cloud or on another computer, say so, and ask the person to run the commands and paste the answers.

## 2. Ask what you cannot see

Ask these together, with your guess for each.
Leave out what the person already said:

1. **Whose computer is it?** A company often forbids private projects, own tools or keys on its laptop. The person checks that with the company, not you. When it is not clear, suggest the cloud.
2. **Can you install programs**, with an administrator password?
3. **Full or light setup?** Show [the comparison](#3-full-is-the-default), and suggest the full one.
4. **Which password manager and which agent app** do you want to use? Name what you found.
5. **Do you have own settings for your agents**, such as dotfiles, and can you reach them from here?

## 3. Full is the default

Suggest the full setup, and show this table with it, so that the person can choose the light one.
Put in what you found, such as "you have 183 GB free".

| | **Full**, our default | **Light** |
| --- | --- | --- |
| Tests on this computer | Web and Android, coded and AI | Web, coded and AI |
| Android tests | Here, before you push | Only on GitHub, after you push |
| When an Android test fails | You try again at once. The app is open after about a minute | Each try is a push, and takes 5 to 10 minutes |
| Disk | Keep 20 GB free. It took about 12 GB on the first Windows laptop | Almost nothing more than the repo and a browser |
| Memory | 16 GB, and you close big programs while a test runs | Less, because only a browser runs |
| Money | Free, except AI tests. For these you need [a key of your own](../../../docs/onboarding.md#ai-tests), and $5 lasts long | The same |
| Work to set up | One more step: the emulator and its phone. Some computers also need an administrator | The shortest |
| Good for | Writing and repairing tests | Web tests only, planning and reviews, or a small computer |

- **Suggest Light yourself** only when the computer cannot do Full: too little memory or disk, or the emulator is not allowed. Say which one it is.
- **Someone can go from Light to Full later.** Nothing has to be done again.
- **When not even Light is allowed**, such as on a company laptop, take the [cloud](../../../docs/setup/cloud.md). It needs only a browser, and accounts for GitHub, Linear and a cloud tool.

Get a yes for the level before you install anything.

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
| Android emulator | On Linux and Windows, only the [command line tools](../../../docs/onboarding.md#the-emulator-without-android-studio), which are smaller | On Linux and Windows |
| | On a Mac, Android Studio | On a Mac |
| | None: open a pull request, and GitHub runs the Android tests | Yes |
| Own settings for agents | The dotfiles of the person | Yes |
| | When they are not allowed here, ask for the three rules they miss most, and put them into the own instructions of the agent on this computer. Never into this repo | No |

When a tool is missing in this table, or an option fails, look on its official page and in recent sources.
Suggest one alternative with its price and what it cannot do.
After it works, add a line here in a pull request.

**The phone in the emulator needs an image with Google APIs, and not with Google Play**, see [the phone](../../../docs/onboarding.md#the-phone-for-android-tests).
Android Studio suggests Google Play first, and then every case that changes a switch of the store stops.
When the person has such a phone already, say so. The command starts the first phone in the list, so ask whether the old one may go, and make the right one instead.

### What is special about each system

- **Mac with Apple silicon:** everything works.
- **Mac with an Intel chip:** `hk` and `agnix` have no ready file for it, so `mise install` stops. See [below](#a-mac-with-an-intel-chip). Homebrew also [stops supporting](https://brew.sh/2026/06/11/homebrew-6.0.0) these Macs in September 2027, so use it only for Git.
- **Windows:** use Git Bash, never WSL. Before you change Windows for the emulator, install it and run `"${ANDROID_HOME:-$LOCALAPPDATA/Android/Sdk}/emulator/emulator" -accel-check` in Git Bash. When it says that WHPX is usable, nothing is missing. Otherwise it needs the Windows feature "Windows Hypervisor Platform", and only an administrator can switch it on. Without it, choose Light.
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

Tell the person at the start that these are the target.
Do not call the computer ready before every "Yes" of its level passed on this computer:

| What | Light | Full |
| --- | --- | --- |
| `mise run check` | Yes | Yes |
| A first commit on a branch has the mark **Verified** on GitHub | Yes | Yes |
| The agent can list the tickets | Yes | Yes |
| Coded web test: `mise run test:web --only LOG-1,APT-1` | Yes | Yes |
| AI web test: `mise run test:web-ai` | Yes | Yes |
| Coded Android test: `mise run test:android --only LOG-1,APT-11`. APT-11 passes only on a phone with the right image | No, GitHub does it | Yes |
| AI Android test: `mise run test:android-ai` | No, GitHub does it | Yes |

- **No case has an AI tag?** That is so since 2027-01-01. Look with `git grep -nE "@(web|android)-ai" -- "*.feature"`. When it finds nothing, leave out both rows about AI, and say so in the table at the end. The computer is ready without them.
- **A case may have changed.** When one has no such tag any more, take another one from `apps/galaxy-access/specs`.
- **The two Android runs go one after the other**, because they use the same phone.
- **Only the owner can use our key for the AI model.** Offer everyone else to make [their own](../../../docs/onboarding.md#ai-tests). When they say no, the computer is ready without the AI tests, and you say so. GitHub runs only the AI cases that a pull request adds or changes. To see one there, start it with `gh workflow run tests.yml -f cases=<number of an AI case>`.
- **A new person waits for the owner**, who gives access and lets their key in. So let them ask on the first day, and do the rest meanwhile.
- **When one fails, find out why.** The mistake can be in our code: on the first Windows laptop, the checks hung and the emulator was never found. Then repair it in a pull request.
- **A platform without tests**, such as Windows and iOS today, is no reason to wait. Name it.

End with three things:

1. A table with coded and AI tests in the columns and the platforms in the rows. Each field says how many cases passed and how long it took, or why it did not run.
2. What this computer cannot do, and what is different from the other computer, such as "Android tests run only on GitHub".
3. An offer to start with a small ticket.

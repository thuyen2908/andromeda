---
title: Joining this repo
type: guide
---

# Joining this repo

For a tester or developer who is new here, guided by an AI agent.

## How the agent guides

1. Run every check in the table that you can run and that installs nothing, before you ask anything. So `mise run check` and `mise run android:open` wait until the person has chosen the setup in step 2.
2. Show a short list: ready, missing, and not needed yet. Suggest the full setup, and show how the light one [compares](../.agents/skills/computer-setup/SKILL.md#3-full-is-the-default).
3. Fix the missing ones one at a time, in the order of the table. Say why each is needed, and check it again before the next one.
4. The person creates accounts, signs in, and types passwords. Do not ask for a password or a private key, and do not open a file that holds one.
5. When you cannot check something, ask. Do not guess that it works.
6. The setup is done when coded and AI tests [pass on this computer](../.agents/skills/computer-setup/SKILL.md#6-prove-it), not when everything is installed. Without a key for the AI model, the coded ones are enough.

## Steps

| Step | How to check | What to do when it is missing |
| --- | --- | --- |
| Computer | A Mac with Apple silicon, or Windows with Git Bash | On Windows, keep the repo out of WSL. For any other computer, or when something may not be installed, use the skill [computer-setup](../.agents/skills/computer-setup/SKILL.md) |
| Git | `git --version` is at least 2.54, and `git config user.name` and `user.email` have a value | See [first installs](#first-installs), and set both with `git config --global user.name "..."` and `user.email`. Also when it is set: show the email and ask if it is the right one, because it is public in every commit |
| Signed commits | `git config commit.gpgsign` says `true`, and `git config user.signingkey` has a value | See [signed commits](#signed-commits). GitHub refuses other commits on `main` |
| mise | `mise --version` is at least the `min_version` in `mise.toml` | See [first installs](#first-installs) |
| The repo and its tools | `mise run check` passes. On a Mac with an Intel chip, two tools must be [built first](../.agents/skills/computer-setup/SKILL.md#a-mac-with-an-intel-chip) | Follow "Start" in the [README](../README.md#start). This also installs `gh`, for the next step |
| GitHub | `gh repo view --json viewerPermission` says `WRITE`, `MAINTAIN` or `ADMIN` | Run `gh auth login`. `gh auth status` shows which accounts are signed in. Ask which one is for this repo, and let the person run `gh auth switch`. If the permission is still missing, ask the owner of the repo for access |
| Linear | The agent can list the tickets of the team | Ask the owner for an invitation. Then connect the agent, as described in [the board](board.md#access), and set [your own settings](setup/linear.md#your-own-settings) |
| Your key for secrets | `fnox exec --only STAGING_WEB_URL -- node --version` prints a version. `fnox provider test age` also passes without a key, so it proves nothing | See [your key](#your-key-for-secrets) |
| Android emulator, not for the light setup | `mise run android:open` prints "The app is open", and ends without an error. It starts an emulator of its own, and leaves one that is already open alone. Then `mise run test:android` runs a real test | Install [Android Studio](https://developer.android.com/studio), and create [a phone](#the-phone-for-android-tests) in its Device Manager. It also works [without Android Studio](#the-emulator-without-android-studio). The command finds the phone by itself, and the emulator has no window. The first time, it also downloads Java and Maestro. See [where tests run](decisions/where-tests-run.md). When it says `[app:download] ERROR task failed`, see [the download failed](#the-download-of-the-app-failed) |
| App files, only for Android and Windows tests | `mise run app:list` shows files on this machine | `mise run app:download`. When it fails, see [below](#the-download-of-the-app-failed) |

## The first day, in order

1. **Is it a laptop of a company?** Ask there first if you may work on this repo and keep a key on it. When not, or when it is not clear, [work in the cloud](setup/cloud.md). The skill [computer-setup](../.agents/skills/computer-setup/SKILL.md) finds a way for each tool that is not allowed.
2. **Write to the owner**, [thuyen2908](https://github.com/thuyen2908), in a private chat. Only the owner can add you to GitHub and Linear, so your agent cannot do this for you. Send your name on GitHub, and your email address for Linear. The owner says when you are in. The table is in the [README](../README.md#get-access-).
3. **Install** Git, mise and your agent, such as [Claude Code](https://code.claude.com/docs/en/setup). Then clone the repo, and run the steps above.
4. **Make your key and your first pull request.** It has only your public key, see [your key](#your-key-for-secrets). Your agent opens it, the owner approves it, and you merge it. Without it, no test can sign in.
5. **Pull `main`**, and let your agent run [the tests that prove it](../.agents/skills/computer-setup/SKILL.md#6-prove-it). From now on, your computer can test. The [reports](https://andromeda-reports.thylia.workers.dev) show how all the other cases do, with the [login for everyone](decisions/evidence-and-reports.md#one-login-for-everyone).
6. **Take a small ticket** from Todo. That is your second pull request, and the first one with real work.

## First installs

Only Git and mise. mise installs everything else, at the right version.

On a Mac, in the terminal:

```sh
brew install git mise
echo 'eval "$(mise activate zsh)"' >> ~/.zshrc
```

On Windows, first in PowerShell:

```powershell
winget install --id Git.Git -e --source winget
irm https://mise.run/powershell | iex
```

Then in a new Git Bash window, which you use for everything after this:

```sh
echo 'eval "$(mise activate bash)"' >> ~/.bashrc
```

Then open a new terminal, and run `mise doctor` there. It must say `activated: yes`.
An agent asks the person to run it, because it can say `no` in the shell of an agent.
When it says `no` in Git Bash, run `echo '. ~/.bashrc' >> ~/.bash_profile` and open it again.

- **Git is too old:** `brew upgrade git`, or `winget upgrade --id Git.Git -e --source winget`. Our own git hook, and its tests, need 2.54.
- **No Homebrew, or a company manages the computer:** use the installers of [Git](https://git-scm.com) and [mise](https://mise.jdx.dev/installing-mise.html), or ask the IT team.

## The download of the app failed

Every Android command first downloads the app, before it starts the emulator.
So when `app:download` fails, nothing is wrong with the emulator or Android Studio.
Run `mise run app:download --app galaxy-access` alone, and look at its message:

| It says | What to do |
| --- | --- |
| `fetch failed` | The computer does not reach GitHub. Check the internet, a VPN or the proxy of a company, then try again |
| `answered 404` | The release is not on GitHub, or the remote `origin` is another repo. Compare `git remote -v` and the release in `builds.json` with the [releases](https://github.com/thuyen2908/andromeda/releases) |
| `answered 500`, 502 or 503 | GitHub has a problem. Try again later |
| `is not the file in builds.json` | The file on GitHub is not the one that we test, or two worktrees on a Mac downloaded it at the same time. Try once more. When it says so again, do not test it, and tell the owner |

## The phone for Android tests

In Android Studio, open **Device Manager**, and add a phone such as Pixel 6.
On the page with the system images, choose one with **Google APIs** in its name or under **Services**, and not **Google Play**, which comes first.
A few cases change [switches of the store](writing-tests.md#switches-of-the-store) on the phone, and only Google APIs gives our tests the admin rights for that.
All other cases run on both.
When you have both phones, the command takes the first one in the list of `emulator -list-avds`, so delete the one with Google Play.

## The emulator without Android Studio

The command line tools of the Android SDK are enough, and much smaller.
The tools need Java, and `mise x` brings it.
Run the commands in the folder of the repo.

### On a Mac

Done on an M1 Mac on 2027-01-01.
It takes about 5 minutes and 6 GB on the disk.

1. **Person:** download the [command line tools](https://developer.android.com/studio#command-line-tools-only) for Apple silicon, and unpack them so that `~/Library/Android/sdk/cmdline-tools/latest/bin` holds `sdkmanager`. Our commands look in this folder, so `ANDROID_HOME` is not needed.
2. **Person:** install the emulator, `adb` and the image of the phone. It can ask you to accept the licenses of Google:

   ```sh
   mise x java@temurin-21.0.13+9.0.LTS -- ~/Library/Android/sdk/cmdline-tools/latest/bin/sdkmanager --sdk_root=$HOME/Library/Android/sdk "platform-tools" "emulator" "system-images;android-34;google_apis;arm64-v8a"
   ```

3. Create the phone, and answer `no` when it asks for a custom hardware profile. Nothing has to be changed in its settings:

   ```sh
   ANDROID_HOME=~/Library/Android/sdk mise x java@temurin-21.0.13+9.0.LTS -- ~/Library/Android/sdk/cmdline-tools/latest/bin/avdmanager create avd -n pixel_6_api_34 -k "system-images;android-34;google_apis;arm64-v8a" -d pixel_6
   ```

4. Is there an older phone with Google Play? Look what is on it, then delete it with `avdmanager delete avd -n <name>`, started like in step 3.

### On Windows

The first Windows laptop was set up like this, in PowerShell:

1. Download the [command line tools](https://developer.android.com/studio#command-line-tools-only), and unpack them so that `<sdk>/cmdline-tools/latest/bin` holds `sdkmanager.bat`. Then set `ANDROID_HOME` for good, with your own folder. After it, open every terminal again and restart your agent, because they know only the old value:

   ```powershell
   [Environment]::SetEnvironmentVariable("ANDROID_HOME", "D:\Android\Sdk", "User")
   ```

2. **Person:** install the emulator, `adb` and the image of the phone. It asks you to accept the licenses of Google:

   ```powershell
   mise x java@temurin-21.0.13+9.0.LTS -- "$env:ANDROID_HOME\cmdline-tools\latest\bin\sdkmanager.bat" "platform-tools" "emulator" "system-images;android-34;google_apis;x86_64"
   ```

3. Create the phone, and answer `no` when it asks for a custom hardware profile:

   ```powershell
   mise x java@temurin-21.0.13+9.0.LTS -- "$env:ANDROID_HOME\cmdline-tools\latest\bin\avdmanager.bat" create avd -n pixel_6_api_34 -k "system-images;android-34;google_apis;x86_64" -d pixel_6
   ```

4. Give it the memory and the graphics card from [the emulator on Windows](decisions/where-tests-run.md#the-emulator-on-windows), in `~/.android/avd/pixel_6_api_34.avd/config.ini`.

## Signed commits

When you already sign commits, only check that the newest one has the mark **Verified** on GitHub.
Otherwise use an SSH key, which works the same on a Mac and in Git Bash.
The person runs these in their own terminal, because the first one asks for a passphrase:

```sh
ssh-keygen -t ed25519 -f ~/.ssh/github_signing
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/github_signing.pub
git config --global commit.gpgsign true
cat ~/.ssh/github_signing.pub
```

Then add the last line that it printed on GitHub, under **Settings, SSH and GPG keys, New SSH key**, with the type **Signing Key**.
The email in `git config user.email` must be a verified email of that GitHub account.

An agent cannot type the passphrase. On a Mac, `ssh-add ~/.ssh/github_signing` in your terminal unlocks the key until you restart. Elsewhere, commit yourself when the agent cannot.

## Your key for secrets

Everyone has a pair of keys.
The **public key** locks a secret, and everyone may see it.
The **private key** opens it, and never leaves your computer.

1. **New developer:** first checks that the disk is encrypted, because the private key is in a file at first. That is FileVault on a Mac, and BitLocker or "Device encryption" on Windows. Without it, stop here, and [work in the cloud](setup/cloud.md) or turn it on.
   Then creates the pair, in their own terminal and not through the agent. The second command prints the public key:

   ```sh
   mkdir -p ~/.config/fnox
   mise x age -- age-keygen -pq=false -o ~/.config/fnox/age.txt
   ```

   In Git Bash on Windows, these two instead, because fnox looks in another folder there:

   ```sh
   mkdir -p ~/AppData/Local/fnox
   mise x age -- age-keygen -pq=false -o ~/AppData/Local/fnox/age.txt
   ```
2. **New developer:** adds the public key with their name to the list `[providers.github.recipients]` in `fnox.toml`, and to no other, and opens a pull request. The agent does this part: a worktree, the title "secrets: let <name> open them", the label `repo:setup`, and "Risk: high, it gives access". It asks the owner in the pull request for step 3.
3. **Someone who already has access:** checks that the key is really theirs, and locks the secrets of this list again on that branch, now also for the new key: `fnox reencrypt -p github`.
   The owner's agent does this, and first reads the diff: it may only add this one person.
4. **The owner** approves it on GitHub.
5. **New developer:** merges it, pulls `main`, and can open the secrets. The agent may do the merge after the approval, see [merge](pull-requests.md#merge).

Why is step 3 not for the agent of the new developer? To lock a secret for one more key, somebody has to open it first, and the new key cannot open anything yet.

To add or change a secret, run `fnox set <NAME>` in your own terminal. It asks for the value and does not show it.
Without anything else, only the owner and Devin can open it.
Add `-p github` when a test needs it, and `-p agents` when it costs money, see [who can open what](decisions/encrypted-secrets.md).

### The private key in 1Password

Then no file on the computer holds it, but 1Password can ask for your fingerprint when a command needs a secret, also before a commit.
On Windows, it asks again for **every** test run and every commit, because 1Password there [allows one process and not the terminal](https://developer.1password.com/docs/cli/app-integration-security/).
When you miss one of its windows, a web test can say that a secret is missing.
So on Windows, better [keep the key in the Credential Manager](#the-private-key-on-windows).

Put this into `~/.config/fnox/config.toml`, or `~/AppData/Local/fnox/config.toml` on Windows, with the item that holds your key:

```toml
[providers.op]
type = "1password"

[providers.age]
type = "age"
merge = true
identity = { provider = "op", value = "op://<vault>/<item>/password" }

[providers.github]
type = "age"
merge = true
identity = { provider = "op", value = "op://<vault>/<item>/password" }

[providers.agents]
type = "age"
merge = true
identity = { provider = "op", value = "op://<vault>/<item>/password" }
```

When `fnox exec --only STAGING_WEB_URL -- node --version` works that way, move `age.txt` to the trash and empty it.
Do the same when you keep the key in the keychain or in another password manager.
Keep the copy there, because nobody else has it.

### The private key on Windows

The Credential Manager is a part of Windows, and nothing asks you when a command needs a secret.
The price: every program that runs under your account can read the key without asking.

1. Run `mkdir -p .scratch/tmp` in the repo, and put this into `.scratch/tmp/fnox.toml` there. Git ignores that folder:

   ```toml
   [providers.keychain]
   type = "keychain"
   service = "fnox"
   ```

2. **Person:** store the key. This one takes it from 1Password and does not show it. Without `op read ... |`, it asks for the key and hides what you paste:

   ```sh
   op read "op://<vault>/<item>/password" | fnox -c .scratch/tmp/fnox.toml set AGE_IDENTITY --provider keychain --key-name age-key
   ```

3. Make the folder `~/AppData/Local/fnox` in your own terminal. When an agent in the Claude desktop app makes it, only that app may see it.
   Then put this into `config.toml` there. When the file already has these parts, such as for 1Password, replace them, because a part may be there only once:

   ```toml
   [providers.keychain]
   type = "keychain"
   service = "fnox"

   [providers.age]
   type = "age"
   merge = true
   identity = { provider = "keychain", value = "age-key" }

   [providers.github]
   type = "age"
   merge = true
   identity = { provider = "keychain", value = "age-key" }

   [providers.agents]
   type = "age"
   merge = true
   identity = { provider = "keychain", value = "age-key" }
   ```

4. Check that `fnox exec --only STAGING_WEB_URL -- node --version` prints a version and nothing asks. Then delete `.scratch/tmp/fnox.toml`.

## Your own second computer

For someone who works here already, and gets another Mac or a Windows laptop.
Tell the agent on the new computer:

> Set up this computer for me. I am not new: I already work on this repo from another computer. My key for the secrets is in 1Password. Clone https://github.com/thuyen2908/andromeda, read `.agents/skills/computer-setup/SKILL.md` and follow it. First show me what is ready and what is missing.

What is different from a new person:

| Step | What to do |
| --- | --- |
| Git, name and email | Only check them |
| Signed commits | With the SSH agent of 1Password, take the same key again: nothing to add on GitHub. Otherwise a new key for this computer |
| Secrets | With the private key in 1Password, no new key and no pull request. Install 1Password and its command line tool, `brew install 1password-cli` or `winget install AgileBits.1Password.CLI`. In the app, switch on **Settings, Developer, Integrate with 1Password CLI**. Then write the [config](#the-private-key-in-1password) with your vault and item, or on Windows [move the key](#the-private-key-on-windows) |
| Without the key in 1Password | Make a new key on this computer, and let it in from the other one, see [your key](#your-key-for-secrets). Give it a name of its own, such as `<name>-laptop`, and keep the line of the other computer |
| GitHub and Linear | Sign in again with `gh auth login`, and connect Linear in the agent |

The passwords for staging stay in `fnox.toml`, also when 1Password has a copy.
Then a test runs the same everywhere, and a changed password is changed in one place.

It works when `fnox exec --only STAGING_WEB_URL -- node --version` prints a version, and [these tests](../.agents/skills/computer-setup/SKILL.md#6-prove-it) pass.

## AI tests

Some cases have no code yet: an AI model looks at the screen, does the steps, and says whether the result is right.
Their tags end with `-ai`, such as `@web-ai`, and [this page](decisions/ai-tests.md) says how it works.

**You can work here without a key for them.**
GitHub runs the AI cases that your pull request adds or changes, and all of them in a full run on `main`.
The only thing you cannot do without a key is to try an AI case on your own computer before you push.

**With a key of your own**, you can.
During a setup, the agent offers it once.
It guides the person through this only after a yes:

1. **Person:** open [openrouter.ai](https://openrouter.ai) and make an account. OpenRouter sells access to the models of many companies.
2. **Person:** under **Credits**, buy a small amount. One case costs less than a cent with our normal model, so $5 is a lot.
3. **Person:** under **Keys**, create a key, name it `andromeda`, and give it a credit limit, such as $5. It is shown only once. Never paste it into a chat, also not to the agent.
4. **Person:** write it into your own shell, so that every worktree has it. On a Mac, add this line to `~/.zshrc`. In Git Bash on Windows, add it to `~/.bashrc`:

   ```sh
   export OPENROUTER_API_KEY="<your key>"
   ```

5. **Person:** open a new terminal, and start the agent again from there, because it knows only what the terminal knew when it started.
6. **Agent:** check that it is there without showing it: `node -e "console.log(Boolean(process.env.OPENROUTER_API_KEY))"` prints `true`. Then run `mise run test:web-ai`. When [no case has an AI tag](decisions/ai-tests.md#where-they-run), there is nothing to run yet.

When it fails with 401, the key is wrong. With 402, the credit or the limit is used up.

## After the setup

Explain the way of working in a few sentences, from [the workflow](workflow.md): ticket, claim, worktree, pull request, and a person who decides what is merged.
Then offer a small ticket from Todo as a first one.
When the board is not connected yet, offer to explain [Galaxy Access](../apps/galaxy-access/overview.md) instead.

If a step was wrong or missing, fix this page in the first pull request.

## For the owner

- **Someone joins:** go through the table under [get access](../README.md#get-access-) in the README, from the top.
- **Someone leaves:** remove them from every tool in that table, remove their public key from every list in `fnox.toml`, and lock all secrets again. Then change the passwords and keys themselves, because the old versions in git still open with the old key.

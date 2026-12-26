---
title: App files
type: guide
---

# App files

How we store, choose and test versions of the Android and Windows apps, and later iOS.

- The files are in **GitHub Releases** of this repo, one release per version.
- The list of versions we test is in **git**, in `apps/<app>/builds.json`, last added first. Each file has a checksum, so everyone tests the same file.
- Files on your own machine go into `apps/<app>/builds/`, which git ignores. `mise run setup` creates it. In a worktree on macOS it is a link to the folder of the main checkout, so all worktrees share the files, and they stay when a worktree is removed.
- On Windows each worktree has its own folder. Run `mise run app:download` there, and keep files that you need for longer in the main checkout.

| Command | What it does |
| --- | --- |
| `mise run app:list` | Shows the versions we test, and the files on this machine |
| `mise run app:download` | Downloads the default version. Add `--version 2.1.0` for another one |
| `mise run app:upload` | Checks new files, and uploads them as a new version |

With more than one app, add `--app <app>`.
Add it also for the first upload of a new app. That creates its `builds.json`, with this version as the default.

## What to ask the developers for

- **Android:** an `.apk`, not an `.aab`, that contains `arm64-v8a`. For the emulator on GitHub, `x86_64` in the same file is best.
- **Windows:** the `.exe`, and how to install it without questions.
- **iOS, later:** a simulator build. An `.ipa` runs only on real iPhones.

One entry in `builds.json` is one version number with a file for each platform.
When Windows and Android have different version numbers, each gets its own entry.
The default version is only one of them, so name the other one with `--version`.

## You received new app files

1. Put them into `apps/<app>/builds/`: an `.apk` for Android, an `.exe` for Windows, and later for iOS a simulator build, which is an `.app` folder packed as a `.zip`.
2. Run `mise run app:upload`. It shows the files with the newest first, and asks for the version.
3. Open a pull request with the change in `builds.json`.

To upload in your browser instead, for example when GitHub's command line tool uses another account, add `--manual`.
It checks the files, updates `builds.json`, and prints the page to open and the files to drop in.

For scripts and agents: `mise run app:upload --version 2.3.0 --file a.apk --file b.exe --yes`.
An agent asks the person before it uploads.

The upload stops when:

- the file is damaged, or is not an app
- an iOS file is built for real iPhones. Ask for a **simulator build**: the `.app` folder, packed as a `.zip`
- the app itself says that it has another version. Some `.exe` files do not say one, and then it is not checked
- the exact same file is already there, or the version already has a different file. Name a new try `2.3.0-rc2`
- GitHub's command line tool is signed in to an account that cannot write to this repo

> [!WARNING]
> Anyone can download release files of a public repo.
> XSofts agreed to that on 2026-12-25. The `.apk` holds some addresses of staging in readable form, and the owner accepted that on 2026-12-26. GitHub cannot limit who downloads from a public repo. A second, private repo could, but then every tester and every run on GitHub needs an extra key.

## Which versions we support

`builds.json` is the list of supported versions.
A version that is not in it is not tested any more.

- **Add** a version with `app:upload`. The list keeps the last 10, so the oldest one drops off.
- **Change the default** by editing `default`, when the new version is the one that people use.
- **Drop** a version earlier by removing its entry. Its release stays on GitHub, so it can come back.

The number is `supportedVersions` in `packages/app-files/src/builds.ts`.

## Not built yet

- **Local tests:** `mise run test` will use the default version, or let you pick a file from the folder, with the newest first.
- **GitHub Actions:** the "Tests" workflow will offer the supported versions as a list. GitHub cannot fill such a list by itself, so a script will write it from `builds.json`, and a check will fail when the two differ.
- **Old versions:** a test for a new feature will say `since: 2.2.0`, and be skipped on older versions instead of failing.
- **The report** will show the version and the checksum that were tested.

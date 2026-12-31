---
title: Heavy tests run on GitHub
type: decision
date: 2026-12-25
---

# Heavy tests run on GitHub

GitHub's standard machines are free for public repos, and keep the load off your own computer.
So that one only needs to run the test you work on.

| Platform | On GitHub | On your own computer |
| --- | --- | --- |
| Web | Linux | Any |
| Android | Emulator on Linux | Google's own emulator, without a window |
| Windows | Windows, [not tried yet](windows-tool.md) | A Windows computer. Not in a virtual machine on a small Mac |
| iOS, later | Simulator on macOS | A Mac with Xcode |

## A full run has parts

A full run tests all cases on `main`, on web and Android, also those that [AI does](ai-tests.md#where-they-run).
Start one on GitHub under [Actions, Tests](https://github.com/thuyen2908/andromeda/actions/workflows/tests.yml) with **Run workflow**, or with `gh workflow run tests.yml --ref main`.
Its [report](evidence-and-reports.md) goes online by itself.
Runs at fixed times are not built yet.

One phone would need 2 to 3 hours for the 388 cases of the owner's list, and five phones about 35 minutes.
So Playwright splits the cases, and GitHub runs the parts at the same time.
`WEB_PARTS` and `ANDROID_PARTS` in `.github/workflows/tests.yml` say how many there are.

- **Raise a number when one of its parts takes more than 15 minutes.** The page of the run shows the time of each part, such as `android 2`.
- **Each Android part takes one of the 19 POS profiles**, which all runs [share](../../apps/galaxy-access/overview.md#activation-codes-and-pos-profiles). When none is free, it waits.
- **A pull request has one part**, so that it takes only one phone. When its Android tests take too long, it needs parts too, or only the cases that it changes.
- **A part that hangs is stopped.** The Android tests stop after 40 minutes and then give their profile back, and GitHub ends an Android part after 55 minutes.
- **Repeat only the parts that failed** with **Re-run failed jobs**. The report then has the new results of these, and the old ones of the others.

## Run only some cases

**Run workflow** has three fields.
When nothing is changed, it is a full run.

| Field | What it takes |
| --- | --- |
| Feature | One feature, such as `appointments (APT)` |
| Or only these cases | A list of features, cases or other tags, such as `APT, ONLINE` or `APT-11`. It counts instead of the first field |
| Platform | All, web or Android |

On your own computer it is `mise run test:web --only APT,LOG-3`, and with GitHub's command `gh workflow run tests.yml -f cases=APT -f platform=web`.

- **No case needs a new tag for this**, because its number starts with the prefix of its feature, see the [features](../../apps/galaxy-access/overview.md#features).
- **A small run is not on the report page.** There, it would look as if all the other cases were gone. Its page on GitHub has the report with the videos for 7 days.
- **A small run waits for no other run**, only for a POS profile when all of them are in use.
- **When nothing fits, the run stops at once** and names the features that have cases.
- **A new feature** comes into the list of `tests.yml` and into the table of the features. A test finds it when one is missing.

## The checks skip macOS

`mise run check` runs on GitHub on Linux and Windows only.
Our scripts treat only Windows differently, so Linux runs the same code as a Mac.
GitHub often had no free Mac within 15 minutes, and then the check failed and blocked the merge.
Bring macOS back when the iOS tests start, or when a script does something only on a Mac.

## The emulator on a small Mac

Android's own emulator runs phone images for Apple silicon directly, so another emulator is not needed.
On an M1 with 16 GB it started in 37 seconds without a window, and used about 1.6 GB of memory of its own, and 3.5 GB together with shared memory. That was without an app, so expect more in a test.
It runs only 64-bit ARM apps, so an `.apk` must contain `arm64-v8a`.

Without a window, the emulator draws with the processor instead of the graphics chip.
On that Mac, Android then stopped responding, and the app never showed its first screen.
So on a Mac, `mise run android:open` and the Android tests start it with `-gpu host`, to use the graphics chip.
That counts only for an emulator that the command starts.
One that you open in Android Studio has its own setting, and the command does not use it.
From nothing to the open app took about 50 seconds, on 2026-12-26.

GitHub's machines have no graphics chip, but more power, and the app opens there too. The whole job takes about 2.5 minutes.
There, messages of Android itself covered the app, such as "Pixel Launcher isn't responding", so the command switches them off.

Google also makes smaller images for tests, called ATD.
They leave out apps and services that tests do not need. We have not tried them yet.

## The emulator on Windows

It works without Android Studio, with only the command line tools of the Android SDK and `ANDROID_HOME`.
On a laptop with an i7-13700HX, an RTX 4060 and 16 GB, from nothing to the open app took 59 seconds, on 2026-12-31.
Its phone is like the one on GitHub: `system-images;android-34;google_apis;x86_64`, a Pixel 6 with 4 cores and 4 GB.
In the `config.ini` of the phone, `hw.gpu.enabled=yes` and `hw.gpu.mode=host` let it use the graphics card.

Ask `emulator -accel-check` before you change Windows.
There, it said that WHPX is usable, although the feature "Windows Hypervisor Platform" was off and WSL was on.

## See the window

The emulator of a command has no window, so it does not get in your way.
Set `ANDROID_WINDOW=1` to watch it, for `mise run android:open` and the Android tests.
The window closes when the command ends.

In PowerShell, where it stays set until you close the terminal:

```powershell
$env:ANDROID_WINDOW = "1"
mise run test:android --only LOG-1
```

In bash or zsh:

```sh
ANDROID_WINDOW=1 mise run test:android --only LOG-1
```

Do not touch the app in the window during a test, because a click changes what the test sees.

## Only our own emulator

A test installs an app, changes settings and empties the staging app.
So on your own computer, the command uses only the emulator that it started, and never one that is already open.

- **It knows its emulator by an ID**, which it gives with `-id` and asks for with `adb emu avd id`. The port cannot tell them apart: when the port in `-port` is taken, the emulator starts anyway and moves to another one.
- **The same phone runs only once.** When it is already open, the command stops after a few seconds and says so. `-read-only` would allow a second one. We did not try it, because both should then have the same device ID, and a [POS profile](../../apps/galaxy-access/overview.md#galaxy-portal) belongs to one device.
- **A run that was killed can leave its emulator behind**, without a window. When no other run uses it, look for its name with `adb devices`, and stop it with `adb -s <name> emu kill`. The program `adb` is in the folder `platform-tools` of the Android SDK.
- **On GitHub** the workflow starts the emulator, so there the command uses the one that is running.

## No paid device provider

Providers of real phones started at about USD 199 a month when we looked in November 2026.
Reconsider this when a bug needs a real phone, a card reader or a receipt printer.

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

## The emulator on a small Mac

Android's own emulator runs phone images for Apple silicon directly, so another emulator is not needed.
On an M1 with 16 GB it started in 37 seconds without a window, and used about 1.6 GB of memory of its own, and 3.5 GB together with shared memory. That was without an app, so expect more in a test.
It runs only 64-bit ARM apps, so an `.apk` must contain `arm64-v8a`.
Google also makes smaller images for tests, called ATD.
They leave out apps and services that tests do not need. We have not tried them yet.

## No paid device provider

Providers of real phones started at about USD 199 a month when we looked in November 2026.
Reconsider this when a bug needs a real phone, a card reader or a receipt printer.

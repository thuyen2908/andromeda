---
title: The Windows tool depends on how the app is built
type: decision
date: 2026-12-25
---

# The Windows tool depends on how the app is built

Not decided yet. On 2026-12-26 we heard that the developers are building the Windows app again with other technology, so we wait for it.

| The app is built with | Tool for coded tests | Why |
| --- | --- | --- |
| Electron or WebView2, so web pages inside a window | Playwright | It can connect to the page inside, and may reuse code of the web tests |
| Anything else | Appium with the [WinCore driver](https://github.com/appium/appium-wincore-driver) | The official driver of the Appium project for Windows. It is new, from 2026 |

AI runs do not depend on this.
Midscene has a [desktop mode](https://midscenejs.com/computer-introduction) that looks at the screen.

## To find out first

1. What the `.exe` is built with.
2. Whether it installs and shows its window on GitHub's free Windows machine. Sources disagree about this, so try it before writing tests.

Replace this page when both are known.

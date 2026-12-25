---
title: AI first, code later
type: decision
date: 2026-12-25
---

# AI first, code later

There is often no time to write a coded test before a release.
So a [scenario](one-spec-for-all-platforms.md) can start with AI doing the steps, and get code later.

- With AI, Midscene looks at the screen and asks an AI model what to do. This needs a paid API key with a spending limit.
- An AI verdict is an opinion. A person looks at the evidence before a release.
- Coded tests run on pull requests. AI runs only on request, because it costs money.
- `Given` steps are always code, also in an AI run. They need passwords and PINs, which the AI model must never see.
- One platform has one tag in a scenario, so a case never runs twice on the same platform.

| | With AI | With code |
| --- | --- | --- |
| Web | Midscene in the browser | Playwright |
| Android, later iOS | Midscene on the emulator | Maestro |
| Windows | Midscene for desktop, not tried yet | [Not decided](windows-tool.md) |

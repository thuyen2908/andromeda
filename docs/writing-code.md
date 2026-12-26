---
title: Writing code
type: guide
---

# Writing code

Tools check what they can: formatting, types, the type `any`, forgotten `await`, import cycles, and unused code.
`mise run fix` repairs the simple ones.
This page holds what tools cannot check.

## Before you write

1. Read the code around your change and follow its style.
2. Look for something that already does it: a function in this repo, then Node or the platform, then a package we have.
3. Look up the current docs of the library at the version in `package.json`. Do not trust your memory for options and names. Start with the official docs. For a public project on GitHub, DeepWiki can answer questions about its code. Never send it anything about our app or our secrets.
4. List what your change must reach: callers, tests, config and pages. All of that belongs to the change.

## How we write

- **Smallest change that fully works.** No option, layer or helper that nobody needs yet. Deleting code is better than adding some.
- **Touch only what the ticket needs.** When you see another problem, name it in the pull request and leave it.
- **Fix the cause, once.** Look at every caller before you change a function, and fix the shared place, not each place where the problem shows.
- **Mark a shortcut** that has a known limit: `// shortcut: reads the whole file, change it when files get over 100 MB`.
- **Keep code next to its use.** Share it when a second place really needs it.
- **Let types say what is allowed.** Prefer a union such as `"web" | "android" | "ios"` over a plain string.
- **Check data when it enters:** files, command line, API replies. Inside, trust the types.
- **Errors say what to do next.** Name the file or value, and the fix. Never swallow an error.
- **Comments say why**, not what. Remove a comment that repeats the code.
- **Works on Windows too:** build paths with `node:path`, and start programs without a shell.
- **Never switch off a rule** for a whole file. For one line, add the reason.

## Tests of our own code

- Test what the code does for its caller, not how it does it.
- See the test fail once before you trust it. For a bug, write the failing test first.
- One behaviour per test, with a name that reads as a sentence.

Tests of the apps have their own page: [writing tests](writing-tests.md).

## Adding a package

Ask whether ten lines of our own code would do.
If not, pin the exact version, and add it to [tools](tools.md) when people should know about it.

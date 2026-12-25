---
title: One folder for Galaxy Access
type: decision
date: 2026-12-25
---

# One folder for Galaxy Access

Web, Android, Windows, and later iOS and iPadOS are one product with the same features.
So they share one folder, `apps/galaxy-access`, and not one project per platform.

| Folder in `apps/galaxy-access` | What is in it | Shared by all platforms |
| --- | --- | --- |
| `features/`, `rules/` | Pages about the product | Yes |
| `specs/` | [Test cases](one-spec-for-all-platforms.md). Tags name the platforms | Yes |
| `shared/` | Code for `Given` steps, such as signing in and preparing data, and for business rules | Yes |
| `web/` | Code for the steps on the web | No |
| `mobile/` | Code and Maestro files for Android, later also iOS and iPadOS | No |
| `windows/` | Code for the steps on Windows | No |

Create a folder when its first file exists.

Android and iOS share `mobile/`, because Maestro runs the same file on both.
Windows has its own folder, because Maestro does not run Windows apps.
Web steps are TypeScript and Maestro files are YAML, so they cannot share the code that taps a button. They share everything else.

## Another product

This repo is for all products of XSofts, and Galaxy Access is the first.

1. Create `apps/<product>/overview.md`, like the one of [Galaxy Access](../../apps/galaxy-access/overview.md): what the product is, its platforms, words and features, and its test environment.
2. Use the same folders as above, when their first file exists.
3. Add the product to the table in the [README](../../README.md#products).

The tools, rules, skills and board are shared.

## Tools and packages

Someone who only tests the web must not install the Android tools.

- One `package.json` for the whole folder, because one runner starts every platform. npm packages are small, so everyone gets them all.
- The large tools are not npm packages: Maestro, Java and the browsers. They belong to the [task](https://mise.jdx.dev/tasks/task-configuration.html#tools) that needs them in `mise.toml`, not to `[tools]`. mise then installs them the first time someone runs that task.

Not built yet. Add `apps/*` to `packages` in `pnpm-workspace.yaml` with the first `package.json`.

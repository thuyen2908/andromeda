<h1 align="center">
  <img src="docs/assets/logo.webp" alt="Andromeda" width="640">
</h1>

End-to-end tests for every XSofts product, from a salon's first appointment to the last receipt 🔭

These tests use an app the way people do. They book the appointment, take the payment, and check that the receipt is right.

Most teams know such tests as slow to set up and hard to write, so only one brave person touches them.
Here, a new teammate should write their first one on day one.
You describe the case in plain English, and that one text is the test for web, Android and Windows.
An AI agent writes it with you, runs the steps that have no code yet, and can take a ticket all the way to a pull request.

## Products

| Product | What it is | Platforms |
| --- | --- | --- |
| [Galaxy Access](apps/galaxy-access/overview.md) | The front desk and back office of nail and beauty salons | Web, Android and Windows. iOS and iPadOS come later |

Every product gets its own folder, see [how to add one](docs/decisions/one-product-folder.md#another-product).

## What works today 🚧

The repo is new.
Its tools, checks, docs and agent skills are in place, so you can start and work on tickets.
The first test of an app is still to come, so nothing runs in plain English or with AI today.
[docs/tools.md](docs/tools.md) shows which tools are set up and which come next.

## New here? 👋

Tell your AI agent:

> Read https://github.com/thuyen2908/andromeda/blob/main/docs/onboarding.md and onboard me.

It checks your computer, helps with what is missing, and explains how we work.
When you already have the repo, say "onboard me" in its folder.
To do it by hand, go on with the next part.

## Start

You need a Mac with Apple silicon, or Windows, with Git and mise. [First installs](docs/onboarding.md#first-installs) has the commands.
On Windows, use Git Bash.
WSL is not supported for development.

```sh
git clone https://github.com/thuyen2908/andromeda.git
cd andromeda
mise trust
mise install
mise run setup
```

mise installs every other tool at the right version.

| Command | What it does |
| --- | --- |
| `mise run setup` | Prepares the checkout. Run it again when skills change |
| `mise run check` | Runs everything a pull request must pass |
| `mise run fix` | Formats the code and fixes simple lint problems |

## Work on something

Open the repo in Claude Code and ask.
It reads [AGENTS.md](AGENTS.md) by itself from version 2.1.277, and can explain the project, the workflow and the tools.

To work through a ticket, see [docs/workflow.md](docs/workflow.md).

## Licence

[All rights reserved](LICENSE): you can read the code, but not reuse it.
The products belong to XSofts, and the skills `grill-me`, `grilling` and `humanizer` have their own licences.

---
title: AI runs a case only when someone asks
type: decision
date: 2026-12-28
---

# AI runs a case only when someone asks

A new test case gets code.
AI can do the steps instead, when a person asks for that, for example because a release comes before there is time for the code.
The owner decided this on 2026-12-28.
Before, every new case started with AI.

- The [scenario](one-spec-for-all-platforms.md) is the same for both. So a case that AI runs can get code later, and only its tag changes.
- With AI, Midscene looks at the screen and asks an AI model what to do. This needs a paid API key with a spending limit.
- An AI verdict is an opinion. A person looks at the evidence before a release.
- AI costs money on every run, so a pull request runs only the AI cases that it adds or changes. A full run on `main` has all of them, see [where they run](#where-they-run).
- `Given` steps are always code, also in an AI run. They need passwords and PINs, which the AI model must never see.
- One platform has one tag in a scenario, so a case never runs twice on the same platform.

| | With AI | With code |
| --- | --- | --- |
| Web | Midscene in the browser | Playwright |
| Android, later iOS | Midscene on the emulator | Maestro |
| Windows | Midscene for desktop, not tried yet | [Not decided](windows-tool.md) |

## How it works

`mise run test:web-ai` and `mise run test:android-ai` run the scenarios with these tags.
Our code signs in, and then each `When` and `Then` goes to Midscene as one sentence.

- **`When`** does something. Midscene looks at the screen, taps, and looks again until the step is done.
- **`Then`** is a question about one picture of the screen. After a no, it asks if the app is still loading, and waits up to 30 seconds for that. On a screen that is ready, it asks three times at most, because each question is one more chance for a wrong yes.
- **On Android**, our code forgets the login of the portal before it loads Midscene. That login can change every store on staging, and Midscene brings many packages.
- **The report** has the video, the last screen, and the file "What the AI saw", with the reason for each answer, the model and the price.
- Midscene can make a report of its own. It is off, because it would hold the address of staging.

> [!WARNING]
> The AI reads everything on the screen, also what we put there ourselves.
> Our video of the web tests writes the step on the page, such as "I see a popup with the text ...".
> The AI would read the expected result there, and the test could never fail.
> So that text is off when AI runs.

## Where they run

The owner decided this on 2026-12-31.
Before, GitHub ran no AI tests, so the report of a full run left them out.

| Where | Which AI cases | Whose key |
| --- | --- | --- |
| A full run on `main` | All | Ours, in the list `agents` of `fnox.toml` |
| A pull request | Only those that it adds or changes. A change above the first case of a file, such as in the `Background`, counts for all its cases | Ours |
| A run of [only some cases](where-tests-run.md#run-only-some-cases) | Those that fit | Ours |
| The computer of the owner, Devin and Claude's cloud | What the command says | Ours |
| Any other computer | What the command says | [Your own](../onboarding.md#ai-tests), and nobody needs one |

**No case has an AI tag today.**
The only one was APT-3, and the owner made it a part of the coded journey APT-1 on 2027-01-01.
The code for AI stays, so the next case needs only its tag.

- They are a part of their own in the run, such as `web ai` and `android ai`, and count for that platform in the dashboard.
- **GitHub says what they cost**: a table with the model and the price of each AI case is on the page of the run, and in the comment on the pull request. The author [copies it into the description](../pull-requests.md#what-an-ai-test-costs).
- A pull request that changes the code behind them, in `apps/galaxy-access/ai`, runs none by itself. Start a run of an AI case on its branch. When there is none, change `@web` of APT-11 to `@web-ai` on your computer, run it there, and do not commit that. Never take a case with a PIN, because the AI must not see it.
- Everyone who can change a test on GitHub could read our key there. The owner accepted that, because its spending limit is low and only the owner can raise it.

## Which model

GPT-6 Luna, through OpenRouter.
Our key there may spend $20 a week.

We chose two models from the [comparison of Midscene](https://www.midscenejs.com/model-comparison.md), the best one and one of the cheapest good ones.
Then we tried both on 2026-12-28 with our first case, APT-3, which opened the zoom control:

| | GPT-6 Luna | Gemini Helium |
| --- | --- | --- |
| Said yes although it was wrong | 0 of 140 | 0 of 140 |
| Said no although it was right | 0 of 40 | 0 of 40 |
| Time for one `Then` | 1.4 seconds | 3.7 seconds |
| The whole case passed on web | 3 of 3 | 2 of 2 |
| The whole case passed on Android | 3 of 3 | 1 of 1 |
| Time for its four steps, web and Android | About 17 and 20 seconds | About 49 and 41 seconds |
| Price of one run | $0.003 to $0.004 | $0.07 to $0.09 |

The first two rows are 36 questions about four real screens, asked five times each.
Examples are another text in the popup, another technician, a disabled button, and a popup that nobody had opened.
Luna also knew a screen that is still loading from one that is ready, 80 of 80 times.
These screens are simple, and Midscene saw Luna miss more than Helium in harder ones.

## When Luna is wrong

Midscene never takes a stronger model by itself.
So the one who looks at the failed test decides, usually an agent:

1. Look at the last screen and at "What the AI saw". When the app is wrong, the test found a bug, and the model stays.
2. When the app is right, make the sentence clearer first. That costs nothing. The expected result stays the same.
3. When Luna is still wrong, try the case three times with Helium: `AI_MODEL=helium mise run test:web-ai --only <number of the case>`.
4. When all three are right, write the model behind the tag of that platform, such as `@web-ai:helium`, with a comment that says what Luna got wrong. Only this case then costs more, and only there, up to 9 cents a run. A tag without a model means Luna.
5. When Helium is wrong too, the case needs code.

A yes from Helium alone proves nothing.
The one who decides has to see in the picture that the app is right.

## Try another model

New models come out all the time, and a cheaper or better one may fit us.
Only a person decides which model is the normal one.

1. Look at the newest [comparison of Midscene](https://www.midscenejs.com/model-comparison.md), and check that OpenRouter has the model.
2. Add one line to `apps/galaxy-access/ai/models.ts`, with a short name. That name then works in a tag, such as `@web-ai:<name>`, and in `AI_MODEL=<name>` for a whole run.
3. Run the cases that we have, at least three times each. Then change expected results on purpose, and count how often it says yes although it is wrong. This number matters more than the price.
4. Add a column to the table under [which model](#which-model), with the date.
5. Keep it, make it the default in the same file, or take the line out again. `mise run check` finds the tags that still use it.

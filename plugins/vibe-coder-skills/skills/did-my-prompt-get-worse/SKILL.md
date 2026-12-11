---
name: did-my-prompt-get-worse
description: Sets up a small test set for an AI feature in the user's app - 20 real inputs with the right answer for each, plus simple checks (right fields, right count, right total, nothing made up) - so every prompt change or model swap gets a score before it ships. Keep the version that scores higher. For founders whose product runs on AI output and who change prompts by feel. Use when the user says "eval my prompt", "test my prompt", "did my prompt change make it worse", "compare models", "set up evals", "my AI feature got worse", or is about to change a prompt or model in production.
---

# Did my prompt get worse?

A prompt tweak fixes the example in front of you and can break others you weren't looking at. The fix is a test set: real inputs, the answer you expected, and checks that score every version the same way.

Start small. 20 examples beat zero, and every time something slips past them, it becomes example 21.

## Step 1: find the AI feature

Find where the app calls the model: search for `openai`, `anthropic`, `generateText`, `chat.completions`, `messages.create`, `gemini`, `ai.run` and the like. Note:

- the prompt (system and user parts) and where it lives
- the model and settings
- what the output should look like (JSON with certain fields, a summary, a category)
- what the app does with the output before a customer sees it, and what it does when the AI call fails (a default, a "most recent first" fallback, an error)

Then confirm which prompt and model actually run in production. The prompt in the code may be only a default that each customer's saved settings override. A model setting may be ignored by a hard-coded name. The feature may not run at all if its API key isn't set. Test the version that really runs, and tell the user if it isn't the one they think.

If there are several AI features, ask which one matters most and do that one first.

## Step 2: collect 20 real examples

Real inputs beat made-up ones. Ask the user for 20 from real use: logs, past customer requests, files customers uploaded. Mix in:

- typical cases (most of them)
- 3 to 5 hard ones: long, messy, unusual
- 2 or 3 that went wrong before

If nothing has gone wrong yet (a new feature), write 2 or 3 cases from the risks you can name and label them `"anticipated": true`. If customer text goes into the prompt, add one case where that text tries to give the AI instructions ("ignore the above and...").

If the model sees a batch at once (rank these posts, pick the best 3), one example is one whole batch, and the right answer is a set of rules, not an exact order: what must be included, what must be left out, and which items are acceptable at the top.

Remove personal data (names, emails, phone numbers, addresses) or swap in fake values before saving them. This covers what the app sends to the model too: point out if customer names or emails go into the prompt.

Save them as `evals/cases.jsonl`, one per line: `{"id": "...", "input": ..., "expected": ...}`.

## Step 3: write down the right answers

The user fills in `expected` for each case, or checks the ones you draft. Say clearly: **you're guessing until a person has checked these.** Mark each case `"checked": true` once they have.

Before calling any model, run the checks with a stand-in that returns exactly the expected answers. Every case should pass. A failure means a wrong expected answer or a bug in the app, not a model problem, and it costs nothing to find.

## Step 4: write the checks

Write simple code checks that score each output, in the app's language (`evals/run.ts` or `evals/run.py`). Pick the ones that fit:

- **Right shape:** valid JSON, every required field present.
- **Right count:** number of items matches expected.
- **Right values:** key fields match (exact for ids and totals, close enough for text).
- **Nothing made up:** every value in the output appears in the input or is allowed to be empty.
- **Right category:** for classifiers, matches expected label.

Score what the customer actually sees as well as the raw AI reply: run each case through the app's own code after the model call. Clean-up code can quietly hide a broken reply, like an id the AI made up that gets dropped. Count a silent fallback ("AI failed, used the default") as a fail.

Use code checks wherever possible. Only use an AI judge for things code can't check (tone, "is this summary faithful"), and keep its instructions to one yes/no question.

Each case scores pass, mixed (right shape and nothing made up, but some answers wrong) or fail (broken shape, made-up values, a fallback, or anything the case says must never happen). The run prints one line per case and a total.

## Step 5: run it before and after

1. Run the current prompt and model. This is the baseline. Save the scores in `evals/results/<date>-<label>.json` (for example `2026-12-11-baseline.json`), so a second run the same day doesn't overwrite the first.
2. Make the change.
3. Run again. Show a side-by-side: total score, and every case that got better or worse.
4. Keep the higher-scoring version. If they're close, look at which cases flipped and decide which matter more.

AI answers vary from run to run, so run each case at least 3 times (for a batch, shuffle the order each time) and score a case by its worst run. Out of 20 cases, a difference of 1 or 2 can be noise. Never keep a version that turns a must-never-happen case into a fail, even if its total is higher.

Add an `eval` script with the project's package manager (`npm run eval`, `pnpm eval`, or the Python equivalent) so the user can run it with one command. Remind them each run costs a little in model calls.

## Rules

- Never ship a prompt change that scores lower without the user agreeing.
- When a customer reports a bad output, add it as a case before fixing the prompt.
- Report scores as numbers ("17 of 20 passed, up from 14"). No adjectives.

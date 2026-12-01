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

If there are several AI features, ask which one matters most and do that one first.

## Step 2: collect 20 real examples

Real inputs beat made-up ones. Ask the user for 20 from real use: logs, past customer requests, files customers uploaded. Mix in:

- typical cases (most of them)
- 3 to 5 hard ones: long, messy, unusual
- 2 or 3 that went wrong before

Remove personal data (names, emails, phone numbers, addresses) or swap in fake values before saving them.

Save them as `evals/cases.jsonl`, one per line: `{"id": "...", "input": ..., "expected": ...}`.

## Step 3: write down the right answers

The user fills in `expected` for each case, or checks the ones you draft. Say clearly: **you're guessing until a person has checked these.** Mark each case `"checked": true` once they have.

## Step 4: write the checks

Write simple code checks that score each output, in the app's language (`evals/run.ts` or `evals/run.py`). Pick the ones that fit:

- **Right shape:** valid JSON, every required field present.
- **Right count:** number of items matches expected.
- **Right values:** key fields match (exact for ids and totals, close enough for text).
- **Nothing made up:** every value in the output appears in the input or is allowed to be empty.
- **Right category:** for classifiers, matches expected label.

Use code checks wherever possible. Only use an AI judge for things code can't check (tone, "is this summary faithful"), and keep its instructions to one yes/no question.

Each case scores pass, mixed or fail. The run prints one line per case and a total.

## Step 5: run it before and after

1. Run the current prompt and model. This is the baseline. Save the scores in `evals/results/<date>-baseline.json`.
2. Make the change.
3. Run again. Show a side-by-side: total score, and every case that got better or worse.
4. Keep the higher-scoring version. If they're close, look at which cases flipped and decide which matter more.

Add `npm run eval` (or the Python equivalent) so the user can run it with one command. Remind them each run costs a little in model calls.

## Rules

- Never ship a prompt change that scores lower without the user agreeing.
- When a customer reports a bad output, add it as a case before fixing the prompt.
- Report scores as numbers ("17 of 20 passed, up from 14"). No adjectives.

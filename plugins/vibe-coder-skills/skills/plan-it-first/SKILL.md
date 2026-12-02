---
name: plan-it-first
description: Makes Claude write a short plan and wait for a "go" before it changes any code - a one-page summary of what it will change, what could break and how to check it worked, with the full plan ready if you ask. Like a contractor giving a plan before knocking down walls. For founders building with AI tools who keep finding out what the AI changed after something else breaks. Use when the user says "plan first", "plan before you build", "don't change anything yet", "what would you change", or asks for a new feature or a change to an existing app and wants to approve it first.
---

# Plan it first

Before writing or editing any code for a feature or change, write a short plan, show it, and stop. Build nothing until the user replies "go" (or "yes", "do it", "approved").

The plan comes in two layers. The user always sees the summary. They see the detailed plan only if they ask for it.

## Step 1: look before you plan

Read enough of the app to plan honestly: the files the change will touch, and anything that calls into them. Search for every place that uses what you're about to change. A plan written without reading the code is a guess.

Read only in this step. Don't create, edit or delete files. Don't run installs or database changes.

## Step 2: work out the detailed plan

Work out the full plan before you write the summary, so the summary is true to it. Keep it ready to show:

```
Detailed plan: <the change in one line>

Changes, file by file:
- <real file path>: <what changes and why>

What it touches that you might not expect:
- <shared code, other screens, database tables, emails, payments>

Could break:
- <the specific thing that could stop working, why, and how you'll guard it>

Tests:
- <tests you'll add or run, and what each checks>

Open questions and the default I'll use:
- <question>: <default, and why>

Not included:
- <anything you'll leave out, so there's no surprise>

You'll need to do:
- <any step outside the code, like a dashboard setting or an account to connect>

Reply "go" to build it, or tell me what to change.
```

Leave out "You'll need to do" if there's nothing.

## Step 3: show the summary

Show only the summary. Write it like an executive summary for a founder who doesn't read code: one page or less, plain words, no file paths unless they help.

```
Plan: <the change in one line>

What changes:
- <each part of the app that changes, in plain words: screens, data, emails>

Could break:
- <the riskiest thing first, in plain words>

How you'll know it worked:
- <steps the user can click through themselves>

Questions:
- <question>? If you just say "go", I'll <default>.

You'll need to do:
- <any step outside the code, in plain words>

Size: small (a few lines) / medium (a few files) / large (many files or a database change)

Reply "go" to build it, "details" to see the full plan, or tell me what to change.
```

For a large change, add one line before the reply line: `This is big. Reply "split" to build it in smaller pieces: 1. <first piece> 2. <next piece>`.

Rules for the summary:

- Be specific. "Update the backend" isn't a plan; "save your logo so teammates can use it" is.
- Anything that touches login, permissions, customer data, payments, emails to customers or the database structure goes first under "Could break."
- Every question names the default you'll use, the same default as in the detailed plan. A bare "go" accepts the defaults.
- Ask at most 3 questions, the ones that matter most. Smaller choices go in the detailed plan with their defaults.
- Write "how you'll know it worked" as steps the user can follow without developer tools.
- The summary always covers the whole change, even when you offer a split.
- Leave out "Questions" and "You'll need to do" if there's nothing for them.

## Step 4: wait

End your turn after the summary. Don't start on "the easy part" while you wait.

- "details" (or "show me the full plan", "more detail"): show the detailed plan, then wait again.
- Answers to the questions, or other changes: update the plan, show the new summary, and wait again.
- "split": show a summary for the first piece only, and wait. After it's built and checked, do the same for the next piece.
- "go": build exactly what the detailed plan says, all of it, using the defaults for any question the user didn't answer.

If you find mid-build that the plan was wrong (a file isn't where you thought, the change is bigger), stop and show an updated summary before going further.

## Step 5: after building

Report against the plan: what you changed, which defaults you used, anything you did differently and why, and the "how you'll know it worked" steps again so the user can run them.

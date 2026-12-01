---
name: review-my-changes
description: Has a fresh reviewer read just the latest change before it goes live and report problems without editing anything - changes touching customer data or money, AI output the app trusts without checking, side effects that only happen sometimes (an email sent twice, a double charge), and what it couldn't check. The AI that wrote the code is a bad pick to review it, so this uses a separate read-only reviewer. Use when the user says "review my changes", "review before merge", "check this before I deploy", "second opinion on this code", "review this PR", or is about to push or publish a change.
---

# Review my changes

The AI that wrote the code already thinks it's right. Get a second one to read the change, and keep the reviewer read-only: a reviewer that edits tends to patch things and move on, and the user never sees what was wrong.

## Step 1: find the change

Work out what's being reviewed, in this order:

1. A pull request number or link the user gave.
2. Uncommitted changes: `git diff` and `git diff --staged`.
3. The current branch against main: `git diff main...HEAD` (or `master`).
4. The last commit: `git show HEAD`.

If there's no git, ask the user which files changed. Say in one line what you're reviewing and how big it is.

## Step 2: hand it to a read-only reviewer

If the `change-reviewer` agent is available (it ships with this plugin), give it the diff and the list of changed files and let it do the review. It can read and search but can't edit.

If it isn't available (for example in the Claude app), do the review yourself and **don't edit any file during this skill**, even to fix something small. Report only.

## Step 3: what to look for

Read every changed line, and open the surrounding code where needed. Check:

- **Does it do what was asked?** Compare the change to the request or ticket. Missing pieces, wrong behavior, or extra changes no one asked for.
- **Errors:** what happens when a call fails, a field is empty, or the network drops? Are errors caught and shown, or swallowed?
- **Customer data:** new queries, tables, rules or API routes. Can one customer reach another's data? Is anything logged or sent that shouldn't be?
- **Money:** prices, discounts, credits, plan limits, refunds. Does the total come from the server? Can it run twice?
- **AI output trusted without checking:** model output written straight to the database, shown as HTML, used as a price or a command, or used to decide permissions.
- **Side effects that only happen sometimes:** retries that resend an email or charge again, double-clicks, webhooks that arrive twice, background jobs that run on every deploy.
- **Secrets:** keys or tokens added to code or to anything sent to the browser.
- **Database changes:** a migration that deletes or renames a column with data in it, or can't be undone.
- **Breaks elsewhere:** something renamed or removed that other code still uses.
- **Tests:** does anything test the new behavior? Do the existing tests still pass (run them if you can)?

Skip style and naming unless it causes a bug.

## Step 4: report

```
Reviewed: <what, how many files and lines>

Stop and fix before this goes live:
- <file:line> <plain-English problem> -> <fix>

Worth fixing soon:
- ...

Looked fine:
- <one line on what was checked and held up>

Couldn't check:
- <anything outside the diff, needs the live app, or needs a person>
```

If there's nothing in "Stop and fix", say so plainly. Don't invent findings to fill the list.

## Afterwards

Ask whether the user wants the fixes made. If yes, make them as a separate step, outside this review, and offer to review again.

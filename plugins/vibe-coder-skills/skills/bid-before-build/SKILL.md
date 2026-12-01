---
name: bid-before-build
description: Makes Claude write a short plan and wait for a "go" before it changes any code - what it will change, which parts of the app it touches, what could break, and how to check it worked. Like a contractor giving a bid before knocking down walls. For founders building with AI tools who keep finding out what the AI changed after something else breaks. Use when the user says "bid first", "plan before you build", "don't change anything yet", "what would you change", or asks for a new feature or a change to an existing app and wants to approve it first.
---

# Bid before build

Before writing or editing any code for a feature or change, write a short plan, show it, and stop. Build nothing until the user replies "go" (or "yes", "do it", "approved").

## Step 1: look before you plan

Read enough of the app to plan honestly: the files the change will touch, and anything that calls into them. Search for every place that uses what you're about to change. A plan written without reading the code is a guess.

Read only in this step. Don't create, edit or delete files. Don't run installs or database changes.

## Step 2: write the bid

Use this format, in plain English, and keep it under 20 lines:

```
Plan: <the change in one line>

What I'll change:
- <file or area>: <what changes, in plain words>

What it touches that you might not expect:
- <shared code, other screens, database tables, emails, payments>

Could break:
- <the specific thing that could stop working, and why>

How to check it worked:
- <steps the user can click through, or the test that will run>

Not included:
- <anything you'll leave out, so there's no surprise>

Size: small (a few lines) / medium (a few files) / large (many files or a database change)

Reply "go" to build it, or tell me what to change.
```

Rules for the bid:

- Name real files and real screens. "Update the backend" isn't a plan.
- Flag anything that touches login, permissions, customer data, payments, emails to customers or the database structure. Put it first under "Could break."
- If the change is large, offer to split it into smaller pieces, each with its own bid.
- If you need a decision from the user (a design choice, what should happen in an edge case), ask it in the bid. Don't pick silently.

## Step 3: wait

End your turn after the bid. Don't start on "the easy part" while you wait.

If the user changes the plan, write the new bid and wait again. If they say "go", build exactly what the bid said. If you find mid-build that the plan was wrong (a file isn't where you thought, the change is bigger), stop and send an updated bid before going further.

## Step 4: after building

Report against the bid: what you changed, anything you did differently and why, and the "how to check" steps again so the user can run them.

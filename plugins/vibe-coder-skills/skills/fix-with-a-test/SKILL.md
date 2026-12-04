---
name: fix-with-a-test
description: Fixes a bug the safe way - first writes a test that fails because of the bug, shows it failing, fixes the code until the test passes, then runs every other test to catch anything the fix broke. The test stays, so the same bug can't quietly come back. For apps built with AI tools where every fix seems to break something else. Use when the user says "fix this bug", "this is broken", "fix with a test", "it broke again", "the fix broke something else", or reports a bug and wants it fixed.
---

# Fix with a test

Every bug fix leaves a test behind. A test is a short script that checks one thing the app should do. Writing it before the fix proves it can catch the bug.

## Step 1: understand the bug

Get the steps to reproduce it: what the user did, what they expected, what happened. If that's unclear, ask. Then find the code responsible. Say in one line what you think the cause is.

## Step 2: find or set up the test tool

Look for an existing test setup: a `test` script in `package.json`, `vitest`, `jest`, `playwright`, `pytest`, a `tests/` or `__tests__/` folder.

If there's none, propose the smallest setup that fits the project (Vitest for most Vite and React apps, Jest for older Node apps, pytest for Python). Tell the user what you'll install and wait for an OK before adding it. Keep the setup to one config file and one test script.

## Step 3: write a test that fails

Write one test that reproduces the bug: it should fail now and pass once the bug is fixed. Name it after the behavior ("doesn't charge twice when Pay is double-clicked"), not the code.

Run it. **Show the user it fails**, with the failure message. If it passes, the test doesn't catch the bug: rewrite it until it fails for the right reason. Don't move on with a test that has never failed.

If the bug can't be tested automatically (a visual glitch, a third-party outage), say so and write down manual check steps instead.

## Step 4: fix the code

Make the smallest change that makes the test pass. Don't refactor nearby code, rename things or fix other issues in the same change. List them for later.

Never change the test to make it pass, unless the test itself was wrong. If so, say why.

## Step 5: run everything

Run the full test suite, not just the new test. If something else now fails, the fix broke it: fix that too or explain the trade-off. Report:

```
Bug: <one line>
Cause: <one line>
Test added: <file and test name>, failed before the fix, passes now
Other tests: <N> passed, <N> failed (and why)
Not covered: <anything the test doesn't check>
```

## If the app has no tests

Say so without making it a big deal. Each bug fixed this way adds one test. That's how most apps get their first test suite.

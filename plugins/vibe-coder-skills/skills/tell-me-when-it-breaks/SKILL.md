---
name: tell-me-when-it-breaks
description: Finds the parts of an app that could stop working without showing an error - a text or email that never sends, a sync or import that stalls, a scheduled job that stops running, sign-ups or orders that drop to zero, a webhook that stops arriving - and sets up a check and an alert for each one. Can build the alerts in Sentry if the app uses it, or as a simple scheduled check otherwise. Use when the user says "silent failures", "what could break without me knowing", "set up alerts", "monitoring", "watchdog", "how do I know if my app stops working", or "set up Sentry alerts".
---

# Tell me when it breaks

An error you'd see. A text that never sent, or a sync that stopped last Tuesday, sits there until a customer asks. The hard part is the list of what could go quiet. Once you have it, each alert is usually a few lines.

## Step 1: find what runs without a person watching

First read what the project already says about this: the README, any `CLAUDE.md` or `AGENTS.md`, roadmaps, specs or runbooks, and any existing alerts (including log lines that are treated as alerts). Build on them instead of inventing a second plan.

Then read the code and list everything that happens in the background or depends on something outside the app:

- **Messages:** emails, texts, push notifications (Resend, SendGrid, Postmark, Twilio).
- **Scheduled jobs:** cron jobs, Supabase scheduled functions, Vercel cron, n8n or Zapier flows, queue workers. Also any job that's meant to run regularly but that nothing actually schedules (someone runs it by hand). Put that first on the list: it stops the day that person forgets.
- **Incoming events:** Stripe and other webhooks, form submissions, imports.
- **Syncs:** anything copying data to or from another service (CRM, Google Sheets, Shopify).
- **AI calls:** steps that can time out or hit a rate limit.
- **The main business events:** sign-ups, orders, bookings, leads. These are the ones that drop to zero quietly.
- **Errors that get swallowed:** every `catch`, fallback or "skip and carry on" that only logs, especially where the job still records itself as succeeded afterwards.
- **Things that expire or run out:** logins to other services, API keys, free-tier email or rate limits.

If you can't see the code, ask the user to list these, and ask which ones they'd be most upset to find broken a week later.

## Step 2: write the failure list

For each item, write how it fails quietly and what the check is:

| What | How it fails quietly | Check | Alert when |
|---|---|---|---|
| Welcome email | Provider rejects it, code swallows the error | Count sent vs sign-ups each hour | Sent < sign-ups for 2 hours |
| Daily sync | Job stops running after a deploy | Record last successful run | No success in 26 hours |
| Orders | Checkout breaks for one browser | Count orders per day | 0 orders on a day that usually has some |
| Message stuck mid-send | Status stays "sending" | Find rows stuck in a state | Stuck over 10 minutes |

Good checks compare against what normally happens ("leads usually come in daily, none for 3 days"), so slow weeks don't page anyone.

Rank the list by what a week of silence would cost, and agree the top 3 to 5 with the user before building anything.

## Step 3: build the checks

Pick the simplest option that fits what the app already uses:

- **The app uses Sentry:** add `Sentry.captureException` where errors are currently swallowed, add cron monitors (`Sentry.withMonitor` or check-ins) for scheduled jobs, and create alert rules. Ask for an auth token only when you're about to call the Sentry API, have the user put it in a local env file, and never print it.
- **No monitoring tool:** write one small scheduled function (Supabase scheduled function, Vercel cron, or a GitHub Actions schedule) that runs each check as a read-only database query and sends a message to the user (email, Slack webhook or text) when one trips. Run it at the pace of what it watches: every 15 minutes for messages, once a day for a weekly sync.
- **No code access:** write the checks as a plain checklist the user runs weekly, plus the exact dashboard each one lives in.

Rules for every check:

- **Alert a person.** Don't auto-retry or auto-resend in the same change: a check that "fixes" things can double-send. Recovery can come later, on purpose.
- Each alert says what broke, since when, and where to look.
- **Don't flood the user.** Send one message listing everything that tripped. A one-off failure is reported once. A problem that persists repeats at most once a day.
- **Watch the watcher.** Send an "all clear" once a week so the user notices if the checks themselves stop, and send alerts through a channel that can't break for the same reason as what it reports (if the email service is down, an email alert about it won't arrive).
- Write down where every check lives, so they can be turned off.

## Step 4: test and report

Trip each check on purpose where it's safe: fake rows in a unit test or a local copy of the database (a row stuck in "sending", an old "last run" time), never test rows in the live database where customers can see them. Then confirm the alert arrives. Then write `tell-me-when-it-breaks.md` in the project root: the failure list, what's now watched, how each alert reaches the user, and what's still unwatched and why.

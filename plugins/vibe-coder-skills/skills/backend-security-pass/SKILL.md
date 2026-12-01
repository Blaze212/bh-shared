---
name: backend-security-pass
description: Reads an app's database rules and server functions (Supabase row level security, migrations, edge functions, Firebase rules, API routes) and ranks what it finds from "fix today" to "plan for it", each with the file, what's wrong in plain English, and the fix. Looks for tables anyone can read, functions that skip the rules, AI and email endpoints anyone can call, and server code that trusts what the browser sends. For founders whose backend was written by an AI tool and never reviewed. Use when the user says "security review", "check my database rules", "check my RLS", "is my backend safe", "review my edge functions", "backend security pass". Read-only.
---

# Backend security pass

The AI tool wrote the database rules and the server code, and often no person has read them since. Read them now and rank what matters. This is an AI first pass: tell the user to have anything critical checked by a person or tested with `can-user-a-see-user-b`.

Read only. Don't change files or run anything against the live database.

## Step 1: find the backend

Look for:

- **Supabase:** `supabase/migrations/*.sql` (tables, row level security, policies, functions), `supabase/functions/*` (edge functions), `supabase/config.toml`.
- **Firebase:** `firestore.rules`, `storage.rules`, `database.rules.json`, `functions/`.
- **Other:** `prisma/schema.prisma` plus `app/api/`, `pages/api/`, `server/`, `api/`, Express or Fastify routes, Convex `convex/`.

If the database rules only live in a dashboard (common with Lovable and Supabase), ask the user to export the schema (`supabase db dump --schema-only`, or the SQL from the dashboard) or paste the policies.

## Step 2: check each area

**Tables and rules**
- Any table with row level security off (Supabase) or `allow read, write: if true` (Firebase). Customer data in one of those is **critical**.
- Policies with `using (true)`, or that let any logged-in user read every row, on tables with customer data.
- Policies that check a column the user can edit themselves (a `role`, `plan`, `is_admin` or `team_id` the user can update).
- Insert and update policies missing a `with check`, so a user can write rows for someone else.

**Functions in the database**
- `security definer` functions callable by `anon` or `authenticated` that read or write other users' data. These skip row level security. Check for `revoke execute ... from public, anon, authenticated` or an `auth.uid()` check inside.

**Server functions and API routes**
- Endpoints that don't check who's calling. Most important: anything that calls an AI model, sends email or SMS, or charges money. Anyone could call those in a loop and run up the bill.
- Endpoints that take a user id, team id, price or plan from the request body instead of the logged-in session.
- The Supabase `service_role` key or other secrets used in code that runs in the browser.
- Webhooks (Stripe and others) that don't verify the signature.
- Errors that send stack traces or database messages back to the browser.
- Missing rate limits on login, sign-up, password reset and AI endpoints.

**Storage**
- Public buckets holding customer files. Signed links that never expire.

## Step 3: report

Write `backend-security-report.md`:

```markdown
# Backend security pass for <app> on <date>

What I read: <folders and files>. What I couldn't see: <dashboard-only settings, anything missing>.

## Fix today
## Fix this week
## Plan for it
## Looked fine
```

Each finding:

```
**<plain-English title>** (file: path:line)
What's wrong: <one or two plain sentences>
What someone could do: <the real-world consequence>
Fix: <the specific change, with a SQL or code snippet if short>
```

Rank by what it would cost the business: customer data exposed or money spent by a stranger first, hardening last. Don't pad the list. Five real findings beat twenty maybes. Mark guesses as "possible" and say what would confirm them.

## Close

Tell the user which 1 or 2 findings to fix first, and that this was an AI review: worth a second look by a person before trusting it with customer data.

---
name: can-customers-see-each-other
description: Tests whether one customer can see or change another customer's data in the user's app - signs in as test account A and tries to read and change test account B's records, then tries again logged out, and as a teammate without access if the app has roles. Lists every attempt that got data back. For founders whose app was built with AI tools (Supabase, Firebase, Lovable, Bolt, Replit). Use when the user says "can users see each other's data", "test my permissions", "check data isolation", "is customer data walled off", "multi-tenant check", or "can user A see user B". Test accounts and test data only.
---

# Can customers see each other?

The bug to worry about most in an app built with AI is a quiet one: customer A opens a link and sees customer B's data. Nothing crashes. This skill tries to cause that on purpose, so it's found by you and not by a customer.

## Ground rules (read these to the user first)

- **Test accounts and test data only.** You're trying to break in. Never use real customer accounts.
- **A test copy of the app is best** (a staging site, a preview deploy, a Supabase branch, or the app running on their computer). If they only have the live app, it's OK with test accounts, but say that a failed write test could leave test junk behind.
- **Never touch data that isn't from the 2 test accounts.**
- **Never print passwords, keys or tokens** in the report. Ask the user to put test logins in a local `.env.test` file (and make sure `.env.test` is in `.gitignore`), or to log in for you in the browser.

## Step 1: set up

Ask for:

1. The app's address (test copy if possible).
2. Two test accounts, A and B, that belong to different customers (or different companies, if the app's customers are businesses). The user brings these: every app signs people up differently, so don't try to make accounts yourself.
3. If the app has roles (admin, member, viewer): a third account on A's team with the lowest role.
4. In B's account, create a few records the user can recognize: a note titled "B-SECRET", an order, a file, whatever the app stores. If you can log in as B, you can make them yourself through the app or the same requests it sends.

Then read the code (if you can see it) to list what to test: every page with an id in its address (`/orders/123`), every table, every server function and API route. If you can't see the code, click through the app as B and write down every address and request that loads B's data.

Mark the server functions and API routes that use an admin key (a service key, service account or database superuser). Those skip the database's own access rules, so each one has to check who's asking by itself. Test them first.

## Step 2: try to get in

**First, a control.** Do each attempt below as A on A's own record. It should work. If it fails too, your request is wrong, and a failed attempt on B's record proves nothing.

For each of B's records, try each of these and write down what happened:

1. **As A, open B's link.** Copy the address of B's record and open it while logged in as A. Also try changing the number or id in the address.
2. **As A, ask the server directly.** If the app uses Supabase, Firebase or an API, repeat the request that loads B's record using A's login (the browser's network tab shows the request; you can replay it with `curl` or a short script). Try reading the whole table without a filter too, for example `select * from orders` through the same client the app uses.
3. **As A, try to change it.** Repeat an update or delete request with B's record id. Use a harmless change, like editing the "B-SECRET" title.
4. **Logged out.** Open B's link and replay the read request with no login.
5. **As the low-role teammate** (if there is one): try the actions only an admin should do.
6. **As B, upgrade yourself.** Try to change your own role, plan, admin flag or billing status, the same way the app saves your name or profile. Then try to turn on a paid feature for yourself.

Supabase apps: the public key in the browser is meant to be public. What matters is row level security on every table. Check the migrations or the dashboard for tables with it turned off, and test those first. Edge functions that use the service-role key skip row level security.

A table or page where B has no records can't prove a door held. Put it under "Not tested" unless you added B's records there first.

When you're done, delete the test records you made, as B. Some apps won't let a user delete everything they made: list what's left.

## Step 3: report

Write `access-test-report.md`:

```markdown
# Can customers see each other? Results for <app> on <date>

Tested as: A, B, logged out, <teammate role>. Environment: <test copy / live>.

## Doors that opened (fix these)
| What | How | Who got in | Read or change |

## Doors that held
<short list>

## Not tested
<pages or tables you couldn't reach, or where B had no records, and why>

## Leftover test data
<test records you couldn't delete, and where they are>
```

Every "door that opened" gets a plain-English line on why it matters ("any logged-in customer can read every order in the system"), the file or table to fix if you can see the code, and the fix in one line.

## Limits

This covers the pages and tables you found. It can't prove there's no other way in. Start with the data that would hurt most if it leaked, and re-run after every change to login or database rules.

---
name: what-can-strangers-see
description: Looks at a live website from the outside, the way any visitor could, and checks the code it sends to browsers for secret keys and emails that shouldn't be there, explains which keys are public on purpose (like Supabase's anon key) and which aren't, and checks the security headers and cross-site settings the site sends back. Read-only - never logs in or tries an attack. For founders whose app was built with AI tools. Use when the user says "what's in my bundle", "are my keys exposed", "check my site's security headers", "scan my site", "what can people see in my code", or gives a site URL and asks if it's safe.
---

# What can strangers see?

Every web app sends code to the browser. Anyone can open it with right click, then Inspect. This skill reads what a stranger could read and tells the owner what shouldn't be there.

## Ground rules

- **The user's own site only.** Ask them to confirm they own it or have permission. Don't scan anyone else's.
- **Read-only.** Fetch public pages and the files they load. No logins, no form submissions, no guessing passwords, no attack tools, no high request rates (a few dozen requests in total is plenty).
- **Never print a full secret.** Show the first 6 and last 4 characters (`sk_liv...9fQ2`) and where it was found.

## Step 1: fetch the site

If you have a shell, run the bundled script on the user's address:

```bash
bash scripts/check_site.sh https://their-site.com
```

It saves the home page, the response headers and every JavaScript file the home page loads into `./bundle-check/`, and prints the headers and any lines matching common key and email patterns.

No shell (the Claude app): fetch the page and its script files with your web tools and do the same checks by reading them.

Also fetch 2 or 3 other important pages (login, the main app page) if they load different scripts.

## Step 2: check the code for secrets

Look through the downloaded JavaScript for:

| Pattern | What it is | Verdict |
|---|---|---|
| `sk_live_`, `rk_live_` | Stripe secret or restricted key | **Critical**: replace it today |
| `sk_test_` | Stripe test secret | Fix soon, it shouldn't ship |
| `pk_live_`, `pk_test_` | Stripe publishable key | Fine, public on purpose |
| `service_role` in a decoded Supabase JWT | Supabase key that skips every rule | **Critical**: replace it today |
| `anon` Supabase JWT, `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Supabase public key | Fine, but only safe if every table has row level security |
| `sk-` followed by 20+ characters, `sk-ant-` | OpenAI or Anthropic key | **Critical**: anyone can run up the bill |
| `AIza...` | Google API key | Check it's restricted to their domain |
| `AKIA...` | AWS access key | **Critical** |
| `ghp_`, `github_pat_` | GitHub token | **Critical** |
| `-----BEGIN ... PRIVATE KEY-----` | Private key | **Critical** |
| Email addresses | Staff or admin emails | Low, unless it's an admin check (see below) |

To decode a Supabase key, base64-decode the middle part of the JWT and read the `role` field.

Also look for logic that should live on a server: admin checks done in the browser (`if (user.email === "...")`), prices or plan limits the browser decides, and comments with internal links or passwords.

## Step 3: check the headers

From the home page response, check each and explain it in a few plain words:

- `Strict-Transport-Security`: forces the secure version of the site.
- `Content-Security-Policy`: limits what scripts can run. Missing is common, medium risk. `Content-Security-Policy-Report-Only` means it's not enforced yet.
- `X-Frame-Options` or `frame-ancestors` in the CSP: stops other sites from embedding the site to trick clicks.
- `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`: small hardening settings.
- `Access-Control-Allow-Origin: *` on an API that uses logins or cookies: any website can call it. On a plain static site it's harmless.

Note where to fix headers for their host (Vercel `vercel.json`, Netlify `_headers`, Cloudflare, Lovable and Bolt hosting settings).

## Step 4: report

Write `bundle-check-report.md`, ranked: **Critical** (fix today), **High** (this week), **Medium**, **Low**, and **Fine on purpose** (things that look scary but aren't, like a Supabase anon key). Each finding: what it is in plain English, where it was found, what someone could do with it, and the fix.

If a secret key was found, the fix is always: replace (rotate) the key in that service's dashboard, then move it to server-side code. Deleting it from the code isn't enough, because old copies are already out there.

## Limits

This only sees what a stranger sees. A clean result says nothing about database rules or server code behind the login. For those, use `is-my-app-secure` and `can-customers-see-each-other`.

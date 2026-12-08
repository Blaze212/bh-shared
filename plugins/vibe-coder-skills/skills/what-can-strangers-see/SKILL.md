---
name: what-can-strangers-see
description: Looks at a live website from the outside, the way any visitor could, and checks the code it sends to browsers for secret keys and emails that shouldn't be there, explains which keys are public on purpose (like Supabase's anon key) and which aren't, and checks the security headers, the http-to-https redirect and the cross-site settings the site sends back. Read-only - never logs in or tries an attack. For founders whose app was built with AI tools. Use when the user says "what's in my bundle", "are my keys exposed", "check my site's security headers", "scan my site", "what can people see in my code", or gives a site URL and asks if it's safe.
---

# What can strangers see?

Every web app sends code to the browser. Anyone can open it with right click, then Inspect. This skill reads what a stranger could read and tells the owner what shouldn't be there.

## Ground rules

- **The user's own site only.** Ask them to confirm they own it or have permission. Don't scan anyone else's.
- **Read-only.** Fetch public pages, the files they load, and the API calls a page makes on its own when it loads. No logins, no form submissions, no guessing passwords, no attack tools. Keep it to about 40 requests in total.
- **Never print a full secret.** Show the first 6 and last 4 characters (`sk_liv...9fQ2`) and where it was found.
- **If you can't confirm something from outside, say so.** Don't send extra requests to test it. Report it as "can't tell from outside" and say what the owner should check.

## Step 1: fetch the site

Ask for the home page address and 1 or 2 other important pages (login, the main app page). Pages that load the same scripts as the home page add nothing, so skip them.

If you have a shell, make a new empty folder outside the user's project, go into it, and run the bundled script with its full path. Give the home page first:

```bash
mkdir -p ~/bundle-check-their-site && cd ~/bundle-check-their-site
bash /full/path/to/what-can-strangers-see/scripts/check_site.sh https://their-site.com https://their-site.com/login
```

The script saves into `./bundle-check/`:

- each page and its response headers in `pages/` (`pages/index.txt` says which is which)
- every script file those pages load from the same site, plus files those scripts name for loading later, such as a chat panel or a lazy-loaded page, in `js/` (`js/index.txt` says which is which, up to 30 files)

It prints the headers, whether plain `http://` redirects to `https://`, possible secrets cut short, the `role` inside each JWT key, and email addresses.

Some apps build file names while they run, so a few files may still be missed. If the site is an app with many screens and the script found only one or two files, skim them for other `.js` file names and fetch those too.

No shell (the Claude app): fetch the same pages and script files with your web tools and do the same checks by reading them. Also fetch `http://their-site.com/` and note whether it redirects to `https://`.

## Step 2: check the code for secrets

Look through the downloaded files for:

| Pattern | What it is | Verdict |
|---|---|---|
| `sk_live_`, `rk_live_` | Stripe secret or restricted key, or a Clerk secret key | **Critical**: replace it today |
| `sk_test_` | Stripe or Clerk test secret | Fix soon, it shouldn't ship |
| `pk_live_`, `pk_test_` | Stripe or Clerk publishable key | Fine, public on purpose |
| JWT with `"role":"service_role"` | Supabase key that skips every rule | **Critical**: replace it today |
| JWT with `"role":"anon"`, `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Supabase public key | Fine, but only safe if every table has row level security |
| `sk-` followed by 20+ characters, `sk-ant-` | OpenAI or Anthropic key | **Critical**: anyone can run up the bill |
| `AIza...` | Google API key | Check it's restricted to their domain |
| `AKIA...` | AWS access key | **Critical** |
| `ghp_`, `github_pat_` | GitHub token | **Critical** |
| `-----BEGIN ... PRIVATE KEY-----` | Private key | **Critical** |
| `0x4AAA...` (Turnstile), `6L...` (reCAPTCHA) | Bot-check site key | Fine, public on purpose |
| Email addresses | Staff or admin emails | Low, unless it's an admin check (see below) |

The script prints the `role` of every JWT it finds. With no shell, base64url-decode the middle part of the JWT (between the two dots) and read `role`.

A key that matches no row, like a chat or analytics widget's `sk_pub_` site key, isn't secret just because its name starts with `sk_`. Check the service's docs, or for the owner's own widget the code that uses it, for whether it's meant to be public before you rank it.

Also look for logic that should live on a server: admin checks done in the browser (`if (user.email === "...")`), prices or plan limits the browser decides, and comments with internal links or passwords. You can't see from outside whether the server checks these again, so report them as "can't tell from outside" unless the code makes it obvious.

## Step 3: check the headers

From the home page response, check each and explain it in a few plain words:

| Check | What it does | If missing |
|---|---|---|
| `http://` redirects to `https://` | Sends visitors to the secure version | **High** if it serves the page over plain http |
| `Strict-Transport-Security` | Tells browsers to always use the secure version | **High** with no redirect, otherwise Medium |
| `Content-Security-Policy` | Limits what scripts can run. `Content-Security-Policy-Report-Only` means it's not enforced yet | Medium (missing is common) |
| `X-Frame-Options` or `frame-ancestors` in the CSP | Stops other sites from embedding the site to trick clicks | Medium |
| `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy` | Small hardening settings | Low |

Cross-site settings: search the downloaded code for `fetch(` and API addresses to find calls a page makes when it loads. The app's own backend counts even on another host, like a Supabase functions address. Fetch one such call once, with an `Origin` header set to the site's address (`curl -sS -D - -o /dev/null -H "Origin: https://their-site.com" <api-url>`), and look at `Access-Control-Allow-Origin`. `*` on an API that uses logins or cookies means any website can call it: High. On a plain static site, or a public API with no logins, it's harmless.

Tell the user where to fix headers for their host. Work out the host from the response headers:

- `x-vercel-id`: Vercel, `headers` in `vercel.json`
- `x-nf-request-id` or `server: Netlify`: Netlify, a `_headers` file
- `server: cloudflare` or `cf-ray`: Cloudflare. The headers look the same whether the site is on Cloudflare Pages or Cloudflare only sits in front of another host, so ask the user which. On Pages, a `_headers` file. Either way, SSL/TLS, then Edge Certificates, has "Always Use HTTPS" and HSTS, and Rules, then Transform Rules, can add headers
- Lovable, Bolt, Replit or another builder's own hosting: its hosting or domain settings. If you can't tell the host, say so and give the Cloudflare and Vercel options

## Step 4: report

Write `bundle-check-report.md` in the same folder as `bundle-check/`, not in the user's project. Start with the site, the pages checked and the date. Then rank the findings:

- **Critical** (fix today). If there are none, say "None found" so a clean result is clear.
- **High** (this week), **Medium**, **Low**. Each finding: what it is in plain English, where it was found, what someone could do with it, and the fix.
- **Fine on purpose**: things that look scary but aren't, like a Supabase anon key. One line each on why it's fine.

If a secret key was found, the fix is always: replace (rotate) the key in that service's dashboard, then move it to server-side code. Deleting it from the code isn't enough, because old copies are already out there.

When you're done, tell the user that `bundle-check/` holds full copies of any keys found, and offer to delete it. Never commit it.

## Limits

This only sees what a stranger sees. A clean result says nothing about database rules or server code behind the login. For those, use `is-my-app-secure` and `can-customers-see-each-other`.

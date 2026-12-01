---
name: who-owns-my-stack
description: Lists every outside service an app depends on - hosting, database, auth, payments, email, AI, storage, analytics, domains - with what each one does and where its keys live, then walks the owner through whose account each one is in, what it costs and what breaks if that person leaves. For founders whose app was built with AI tools and picked up services along the way. Use when the user says "who owns my stack", "what services does my app use", "list my accounts", "what am I paying for", "handover checklist", "bus factor", or is about to hire a developer, sell, raise or move hosts.
---

# Who owns my stack?

Apps built with AI pick up services fast: a database here, an email sender there, a payment account someone opened on a personal card. Before anyone can move, fix or sell the app, they need the list.

## Step 1: find every service

Read only. Look in:

- `package.json`, `requirements.txt` and similar for service SDKs (`@supabase/supabase-js`, `stripe`, `openai`, `@anthropic-ai/sdk`, `resend`, `twilio`, `firebase`, `@clerk/*`, `posthog`, `@sentry/*`).
- Environment variable names in `.env.example`, config files and code (`process.env.X`, `import.meta.env.X`, `Deno.env.get("X")`). Names only. Never print values.
- Hosting and deploy files: `vercel.json`, `netlify.toml`, `wrangler.toml`, `fly.toml`, `.replit`, `render.yaml`, `Dockerfile`, `.github/workflows/`.
- Database setup: `supabase/`, `prisma/`, `firebase.json`, connection strings by name.
- Links in the code to outside URLs (APIs, webhooks, CDNs, fonts, analytics scripts).
- The builder itself: Lovable, Bolt, Replit, Bubble, v0. It's a service too.

Don't forget the ones that aren't in the code: the domain registrar, DNS (often Cloudflare), the GitHub account, the app store accounts, the Google Workspace that owns the support email.

## Step 2: build the list

For each service, fill in what you can see:

| Service | What it does for the app | How the app connects | Key names | Where keys are set |
|---|---|---|---|---|
| Supabase | Database and logins | `@supabase/supabase-js` | `SUPABASE_URL`, `SUPABASE_ANON_KEY` | Vercel env vars |

## Step 3: ask what the code can't tell you

Go through the list with the user, a few services at a time. For each one ask:

1. **Whose account is it in?** (Founder, co-founder, a contractor, an ex-employee, a personal email?)
2. **Who else can log in?** Is there a second admin?
3. **Whose card pays for it, and roughly what does it cost a month?**
4. **What breaks if that person leaves or the card fails?**

Flag as **risk** any service where: only one person can log in, it's on a personal email or card, it's in a contractor's or ex-employee's account, or no one knows who owns it.

## Step 4: write it down

Write `stack-owners.md`:

```markdown
# Who owns <app>'s stack (as of <date>)

## Services
| Service | What it does | Account owner | Second admin | Paid by | Monthly cost | Keys live in |

## Risks, most urgent first
1. <service>: <why it's a risk> -> <the fix, e.g. "add a second admin", "move to a company email", "transfer the domain">

## Keys to replace
<Any key that a former team member or contractor had access to. Replace it in the service's dashboard, then update it where the app reads it.>

## Not found in the code
<Services the user mentioned that the code doesn't show, and the reverse.>
```

Never write passwords, key values or card numbers into this file. It's a map of who to ask, not a vault.

## Close

Give the user the top 3 risks in chat and the one to fix this week. Suggest keeping `stack-owners.md` somewhere the whole team can find it and updating it whenever a service is added.

---
name: who-owns-what
description: Lists every outside service an app depends on - hosting, database, auth, payments, email, AI, storage, analytics, domains - with what each one does and where its keys live, then walks the owner through whose account each one is in, what it costs and what breaks if that person leaves. For founders whose app was built with AI tools and picked up services along the way. Use when the user says "who owns my stack", "what services does my app use", "list my accounts", "what am I paying for", "handover checklist", "bus factor", or is about to hire a developer, sell, raise or move hosts.
---

# Who owns what?

Apps built with AI pick up services fast: a database here, an email sender there, a payment account someone opened on a personal card. Before anyone can move, fix or sell the app, they need the list.

## Step 1: find every service

Read only. Look in:

- `package.json`, `requirements.txt` and similar for service SDKs (`@supabase/supabase-js`, `stripe`, `openai`, `@anthropic-ai/sdk`, `resend`, `twilio`, `firebase`, `@clerk/*`, `posthog`, `@sentry/*`). Many AI-built apps skip the SDK and call the API directly, so also search for `fetch(` or `axios` calls to outside addresses like `https://api.`.
- Environment variable names in `.env.example`, config files and code (`process.env.X`, `import.meta.env.X`, `Deno.env.get("X")`, helpers like `requireEnv("X")`, and names built at runtime), plus `${{ secrets.X }}` in CI files. Names only. Never print values.
- Hosting and deploy files: `vercel.json`, `netlify.toml`, `wrangler.toml`, `fly.toml`, `.replit`, `render.yaml`, `Dockerfile`, `.github/workflows/`.
- Database setup: `supabase/`, `prisma/`, `firebase.json`, connection strings by name.
- Links in the code to outside URLs (APIs, webhooks, CDNs, fonts, analytics scripts).
- The builder itself: Lovable, Bolt, Replit, Bubble, v0, or the AI coding tool and project tracker you build with. It's a service too.
- The project's own docs: `README`, `docs/`, runbooks and any setup or deploy scripts. They often say whose key pays, which jobs run on someone's own computer, and which settings were typed into a dashboard by hand (host environment variables, login email settings, a secret manager like Doppler or 1Password) where no code file shows them.

Don't forget the ones that aren't in the code: the domain registrar, DNS (often Cloudflare), the GitHub account, the app store accounts, the Google Workspace that owns the support email.

Also look for:
- **Logins tied to one person:** a cloud service account or deploy token in CI, a database access token, a personal GitHub token.
- **Who owns the code:** whether the code sits in a company GitHub org or someone's personal account.
- **Cloud billing:** the billing account, which can be separate from whoever owns the project.
- **Per-customer logins:** accounts the app uses for each customer.
- **Jobs on one person's computer:** anything that runs from someone's own laptop.
- **Hard-coded domain names:** any domain baked into things customers already have.
- **Connected accounts:** places where moving one account breaks another (a deploy that trusts the repo by name).

Note anything that's only planned in a doc but doesn't exist yet as planned, not live.

## Step 2: build the list

For each service, fill in what you can see:

| Service | What it does for the app | How the app connects | Key names | Where keys are set | Evidence |
|---|---|---|---|---|---|
| Supabase | Database and logins | `@supabase/supabase-js` | `SUPABASE_URL`, `SUPABASE_ANON_KEY` | Vercel env vars, GitHub secrets | `lib/supabase.ts:3` |

A key often has copies in several places (a secret manager, the host's settings, CI secrets, a laptop). List every place, and flag any copy that's missing or was typed in by hand with no record. Mark anything you're guessing as unconfirmed.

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
| Service | What it does | Account owner | Second admin | Paid by | Monthly cost | Keys live in | What breaks if they leave | Evidence |

## Risks, most urgent first
1. <service>: <why it's a risk> -> <the fix, e.g. "add a second admin", "move to a company email", "transfer the domain">

## Keys to replace
<Any key that a former team member or contractor had access to, any key tied to one person's own account, and any key nothing uses any more. Replace or remove it in the service's dashboard, then update it where the app reads it.>

## Not found in the code
<Services the user mentioned that the code doesn't show, and the reverse.>
```

Save it in `docs/` (or the project root). Never write passwords, key values or card numbers into this file. It's a map of who to ask, not a vault. If it will be committed to the code, write people's roles ("founder", "contractor") instead of their personal email addresses.

## Close

Give the user the top 3 risks in chat and the one to fix this week. Suggest keeping `stack-owners.md` somewhere the whole team can find it and updating it whenever a service is added.

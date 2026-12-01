---
name: how-does-my-app-work
description: Reads an app's code and draws a one-page map of how it works - every screen and what it reads or saves, the database tables, every outside service (payments, email, AI, auth), and where customer data goes after someone hits submit. Written for founders who built their app with AI tools (Lovable, Bolt, Replit, Cursor, v0) and never saw the wiring. Use when the user says "how does my app work", "how does my app work", "draw my app", "explain my codebase", "what does my app connect to", or before handing an app to a new developer.
---

# How does my app work?

Draw one page that shows how the user's app actually works, in plain English. The reader built the app with an AI tool and knows every screen, but not the wiring behind them.

## Before you start

You need the app's code. If you can't see any code:

- In Claude Code, ask the user to open the app's folder (or `cd` into it) and run you again.
- In the Claude app, ask them to connect the GitHub repo (the + button, then "Add from GitHub") or upload a zip of the code.
- Lovable, Bolt and Replit can all push the code to GitHub. If they don't know how, tell them to look for the GitHub button in their builder.
- Bubble and other no-code tools don't produce code you can read. Say so plainly and offer to map the app from screenshots of their data tab and workflows instead.

Read only. Don't change any file.

## Step 1: find the shape of the app

Look at, in this order:

1. The package or project file (`package.json`, `requirements.txt`, `pyproject.toml`, `Gemfile`) for the framework and the outside services it pulls in.
2. The routes or pages folder (`app/`, `pages/`, `src/pages/`, `src/routes/`, `routes/`) for every screen.
3. Database setup: `supabase/migrations/`, `prisma/schema.prisma`, `drizzle/`, `models/`, `schema.sql`, Firebase rules.
4. Server code: `supabase/functions/`, `api/`, `server/`, `functions/`, `netlify/functions/`, `app/api/`.
5. Environment variable names in `.env.example`, config files and code (`process.env.X`, `import.meta.env.X`, `Deno.env.get`). Names only. Never print a value.

Big repo: list the folders first and sample. Don't read every file.

## Step 2: build the map

Collect four lists:

- **Screens:** each page a user can reach, and what it reads or saves (which table, which service).
- **Data:** each table or collection, one line on what's in it, and whether it holds customer data.
- **Outside services:** each one (Stripe, Supabase, Firebase, OpenAI, Anthropic, Resend, SendGrid, Twilio, Clerk, Auth0, PostHog, Sentry, and so on), what the app uses it for, and whether it's called from the browser or the server.
- **Customer data flow:** for the 1 to 3 most important forms (sign-up, checkout, the main thing the app does), trace where the data goes after submit, step by step.

## Step 3: write the map

Save `app-map.md` in the project root (in the Claude app, show it as a document instead). Use this layout:

```markdown
# How <app name> works

<2 sentences: what the app does and what it's built with, in plain words.>

## The map

```mermaid
flowchart LR
  ...screens on the left, server and database in the middle, outside services on the right...
```

## Screens
| Screen | What it does | Reads or saves |

## Your data
| Table | What's in it | Customer data? |

## Outside services
| Service | What it's for | Called from |

## Where customer data goes
<For each traced form, a short numbered list of the hops.>

## Things I couldn't tell from the code
<Anything that only shows up while the app runs: settings in a dashboard, data that comes from a webhook, background jobs.>
```

Keep the diagram readable: 25 boxes at most. Group small screens ("Settings pages") rather than drawing each one. Label arrows with what moves ("order details", "login").

## Step 4: tell the user

In chat, give the 3 things a new engineer would want to know first: the riskiest connection (customer data or money leaving the app), anything surprising (a service called straight from the browser with a secret key, a table nothing seems to use), and the one area the map couldn't see. Point them to `app-map.md`.

## Rules

- Plain English. Explain any technical term in a few words the first time.
- Say what you saw, with the file it came from. If you're guessing, say "probably."
- Never print secret values, even if they're in the code. If you see one, say which file it's in and tell the user to treat it as leaked and replace it.

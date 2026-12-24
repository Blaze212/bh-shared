# bh-shared: free skills for vibe coders

12 free skills for founders who built their app with AI tools like Lovable, Bolt, Replit or Cursor. Each one runs a check I'd want done before trusting an app with paying customers.

A skill is a small set of instructions you add to your AI assistant once. After that, you ask for it by name ("how does my app work") and it does that job the same way every time.

Are you a fractional looking for roles? Go to [prompts for fractionals](#prompts-for-fractionals).

Made by Barton Holdridge, Fractional AI Engineer. Free to use and share (MIT license).

## The 12 skills

| Day | Skill | What it does | Download |
|---|---|---|---|
| 1 | how-does-my-app-work | Draws one page showing how your app works: screens, data, outside services, and where customer data goes | [zip](downloads/how-does-my-app-work.zip) |
| 2 | plan-it-first | Makes the AI write a short plan and wait for your "go" before it changes any code | [zip](downloads/plan-it-first.zip) |
| 3 | be-brutally-honest | Gets an honest critique: the strongest reasons your plan fails, and no caving when you just disagree | [zip](downloads/be-brutally-honest.zip) |
| 4 | fix-with-a-test | Fixes a bug by first writing a test that catches it, so it can't quietly come back | [zip](downloads/fix-with-a-test.zip) |
| 5 | can-customers-see-each-other | Logs in as one test customer and tries to reach another's data | [zip](downloads/can-customers-see-each-other.zip) |
| 6 | what-can-strangers-see | Looks at your live site like a stranger would, for exposed keys and missing security settings | [zip](downloads/what-can-strangers-see.zip) |
| 7 | is-my-app-secure | Reads your database rules and server code and ranks what to fix first | [zip](downloads/is-my-app-secure.zip) |
| 8 | checkout-stress-test | Tries every mix of products, bundles and discount codes before customers do | [zip](downloads/checkout-stress-test.zip) |
| 9 | did-my-prompt-get-worse | Builds a 20-example test so you know if a prompt or model change made things better or worse | [zip](downloads/did-my-prompt-get-worse.zip) |
| 10 | review-my-changes | A second AI reviews each change before it goes live, and reports without editing | [zip](downloads/review-my-changes.zip) |
| 11 | tell-me-when-it-breaks | Finds what could stop working without an error, and sets up an alert for each | [zip](downloads/tell-me-when-it-breaks.zip) |
| 12 | who-owns-what | Lists every service your app runs on, whose account it's in, and what breaks if they leave | [zip](downloads/who-owns-what.zip) |

Want them all? [all-skills.zip](downloads/all-skills.zip) has every skill folder.

To download a zip, click its link above, then click the download button (the arrow) on the GitHub page that opens.

## A skill for Claude and Claude Duet

| Skill | What it does | Download |
|---|---|---|
| duet-handoff | Helps Claude and Claude Duet find and edit the same docs and artifacts, so you don't lose work or start over when you switch | [zip](downloads/duet-handoff.zip) |

This one isn't in all-skills.zip or the plugin, so download it here. Then follow the [Claude app steps](#claude-app-claudeai-desktop-or-web), signed in to the same Claude account you use in Duet.

## Which assistant can I use?

Most of these skills read your app's code. That works best in a tool that can see your code: Claude Code, Cursor, Codex or the Gemini command-line tool. In a chat app (Claude, ChatGPT, Gemini), connect your GitHub repo or upload your code first.

Lovable, Bolt and Replit can all push your code to GitHub. Look for the GitHub button in your builder. Bubble doesn't produce code you can read, so the code-reading skills won't work there. be-brutally-honest and who-owns-what still will.

The menus below were checked in December 2026. These apps change their menus often, so if a button has moved, search the app's help for "skills".

## Add a skill to Claude

### Claude app (claude.ai, desktop or web)

Works on every plan, including Free.

1. Turn on code execution: **Settings**, then **Capabilities**, then switch on **Create and edit files** (it may be called "Code execution" on your screen).
2. Open the upload screen. The menu depends on which layout you have:
   - If you see **Plugins** in the sidebar, click it, then click **Add**, then **Upload plugin**. It takes a single skill's zip too.
   - If you see **Customize** in the sidebar, go to **Customize**, then **Skills**. Click **+**, then **Create skill**, then **Upload a skill**.
3. Pick the zip you downloaded. Don't unzip it first.
4. Make sure the skill is in your list and switched on.

On a Team or Enterprise plan, an owner has to allow skills first under **Organization settings**, then **Plugins & skills**.

**Add all 12 at once:** go to **Customize**, then **Plugins**, click **Add**, then **Add marketplace**, and type `Blaze212/bh-shared`. Then install **vibe-coder-skills**.

### Claude Code

Type this in Claude Code:

```
/plugin marketplace add Blaze212/bh-shared
```

Then:

```
/plugin install vibe-coder-skills@bh-shared
```

That installs all 12. To get updates later, run `/plugin marketplace update bh-shared`.

In the Claude desktop app's Code tab, you can also click **+**, then **Add plugins**, and add `Blaze212/bh-shared` there.

Prefer one skill? Unzip it and put the folder in `.claude/skills/` inside your project (or `~/.claude/skills/` to have it in every project).

## Add a skill to Gemini

### Gemini app (gemini.google.com)

Works with a personal Google account on the web or the Mac app (not the phone app yet).

1. In the sidebar, click **Customize** (it may be under **More**), then **Skills**.
2. Click **Create**, then **Upload**.
3. Pick the zip you downloaded and click **Open**, then **Upload**.
4. Check the details and click **Create**.

Work and school Google accounts are scheduled to get skills in 2027.

### Gemini on the command line (Gemini CLI or Antigravity)

1. Unzip the skill.
2. Move the folder into `.gemini/skills/` inside your project. If you've moved to Antigravity, use `.agents/skills/` instead.
3. Start a new session and ask for the skill by name.

## Add a skill to OpenAI

### ChatGPT

Skills in ChatGPT are only on Business, Enterprise, Edu and Healthcare plans right now, and an admin has to turn on skill uploads first.

1. In the sidebar, click **Plugins**.
2. Open the **Skills** tab.
3. Click **Add**, then **Upload from your computer**, and pick the zip.
4. Wait for ChatGPT's security check to finish. The skill can be used once it's approved.

On Free, Plus or Pro, use Codex below instead.

### Codex (the ChatGPT desktop app's Codex, the Codex command line, or the editor extension)

1. Unzip the skill.
2. Move the folder into `.agents/skills/` inside your project. To have it in every project, use the `.agents/skills/` folder in your home folder instead.
3. Start a new Codex chat and ask for the skill by name.

## Add a skill to Cursor

Cursor reads skills on its own.

1. Unzip the skill.
2. Move the folder into `.cursor/skills/` inside your project. (Cursor also reads `.claude/skills/` and `.agents/skills/`, so if you set it up for Claude Code or Codex, Cursor already sees it.)
3. Check it's there under **Customize**, then **Skills**.
4. In the Agent chat, type `/` and the skill's name to use it.

## Using a skill

Just ask in plain words. "How does my app work?" "Plan it first: add team invites." "Is anyone able to see another customer's data?" The assistant picks the right skill from what you ask.

A few of the skills test your live app. They tell you to use test accounts and test data, never real customers. Please do.

## Prompts for fractionals

These aren't skills, so there's nothing to install. Open one, copy the message and paste it into your assistant.

| Prompt | What it does | Works in |
|---|---|---|
| [Fractional job watcher](prompts/fractional-job-watcher.md) | Checks the fractional job boards twice a week and scores each new role from 0 to 10 against your own offer. It learns from what you tell it about the results | Claude Duet |

## For people changing these skills

- Skills live in `plugins/vibe-coder-skills/skills/`. Each is a folder with a `SKILL.md`.
- After changing a skill, rebuild the zips: `bash scripts/build-zips.sh`.
- Check everything: `claude plugin validate . --strict` and `claude plugin validate ./plugins/vibe-coder-skills --strict`.
- Bump `version` in `plugins/vibe-coder-skills/.claude-plugin/plugin.json` so Claude Code users get the update.

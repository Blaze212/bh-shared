# bh-shared: free skills for vibe coders

12 free skills for founders who built their app with AI tools like Lovable, Bolt, Replit or Cursor. Each one runs a check I'd want done before trusting an app with paying customers.

A skill is a small set of instructions you add to your AI assistant once. After that, you ask for it by name ("map my app") and it does that job the same way every time.

Made by Barton Holdridge, Fractional AI Engineer. Free to use and share (MIT license).

## The 12 skills

| Day | Skill | What it does | Download |
|---|---|---|---|
| 1 | map-my-app | Draws one page showing how your app works: screens, data, outside services, and where customer data goes | [zip](downloads/map-my-app.zip) |
| 2 | bid-before-build | Makes the AI write a short plan and wait for your "go" before it changes any code | [zip](downloads/bid-before-build.zip) |
| 3 | make-it-push-back | Gets an honest critique: the strongest reasons your plan fails, and no caving when you just disagree | [zip](downloads/make-it-push-back.zip) |
| 4 | fix-with-a-test | Fixes a bug by first writing a test that catches it, so it can't quietly come back | [zip](downloads/fix-with-a-test.zip) |
| 5 | can-user-a-see-user-b | Logs in as one test customer and tries to reach another's data | [zip](downloads/can-user-a-see-user-b.zip) |
| 6 | whats-in-my-bundle | Looks at your live site like a stranger would, for exposed keys and missing security settings | [zip](downloads/whats-in-my-bundle.zip) |
| 7 | backend-security-pass | Reads your database rules and server code and ranks what to fix first | [zip](downloads/backend-security-pass.zip) |
| 8 | checkout-stress-test | Tries every mix of products, bundles and discount codes before customers do | [zip](downloads/checkout-stress-test.zip) |
| 9 | eval-my-prompt | Builds a 20-example test so you know if a prompt or model change made things better or worse | [zip](downloads/eval-my-prompt.zip) |
| 10 | review-before-merge | A second AI reviews each change before it goes live, and reports without editing | [zip](downloads/review-before-merge.zip) |
| 11 | silent-failure-watch | Finds what could stop working without an error, and sets up an alert for each | [zip](downloads/silent-failure-watch.zip) |
| 12 | who-owns-my-stack | Lists every service your app runs on, whose account it's in, and what breaks if they leave | [zip](downloads/who-owns-my-stack.zip) |

Want them all? [all-skills.zip](downloads/all-skills.zip) has every skill folder.

To download a zip, click its link above, then click the download button (the arrow) on the GitHub page that opens.

## Which assistant can I use?

Most of these skills read your app's code. That works best in a tool that can see your code: Claude Code, Cursor, Codex or the Gemini command-line tool. In a chat app (Claude, ChatGPT, Gemini), connect your GitHub repo or upload your code first.

Lovable, Bolt and Replit can all push your code to GitHub. Look for the GitHub button in your builder. Bubble doesn't produce code you can read, so the code-reading skills won't work there. make-it-push-back and who-owns-my-stack still will.

The menus below were checked in December 2026. These apps change their menus often, so if a button has moved, search the app's help for "skills".

## Add a skill to Claude

### Claude app (claude.ai, desktop or web)

Works on every plan, including Free.

1. Turn on code execution: **Settings**, then **Capabilities**, then switch on **Create and edit files** (it may be called "Code execution" on your screen).
2. Go to **Customize**, then **Skills**.
3. Click **+**, then **Create skill**, then **Upload a skill**.
4. Pick the zip you downloaded. Don't unzip it first.
5. Make sure the skill is switched on in the list.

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

Just ask in plain words. "Map my app." "Bid before you build: add team invites." "Is anyone able to see another customer's data?" The assistant picks the right skill from what you ask.

A few of the skills test your live app. They tell you to use test accounts and test data, never real customers. Please do.

## For people changing these skills

- Skills live in `plugins/vibe-coder-skills/skills/`. Each is a folder with a `SKILL.md`.
- After changing a skill, rebuild the zips: `bash scripts/build-zips.sh`.
- Check everything: `claude plugin validate . --strict` and `claude plugin validate ./plugins/vibe-coder-skills --strict`.
- Bump `version` in `plugins/vibe-coder-skills/.claude-plugin/plugin.json` so Claude Code users get the update.

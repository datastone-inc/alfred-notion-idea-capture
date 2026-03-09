<!-- markdownlint-disable MD013 MD033 MD041 -->
<p align="center"><img src="assets/datastone_logo.png" width="300" alt="dataStone logo" /></p>
<!-- markdownlint-enable MD033 MD041 -->

# Alfred Notion Idea Capture

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Python 3](https://img.shields.io/badge/Python-3-blue.svg)](https://www.python.org/)
[![Alfred Powerpack](https://img.shields.io/badge/Alfred-Powerpack-5C1F87)](https://www.alfredapp.com/powerpack/)
[![Notion API](https://img.shields.io/badge/Notion-API-000?logo=notion&logoColor=white)](https://developers.notion.com/)
[![Built with Claude Code](https://img.shields.io/badge/Built%20with-Claude%20Code-blueviolet.svg)](https://claude.ai/code)

Capture fleeting ideas to Notion without leaving your task. Type a keyboard shortcut, write the thought, hit Return — you're back to what you were doing in under 3 seconds.

Built for [Alfred](https://www.alfredapp.com/) on macOS and [Notion](https://www.notion.so/) for knowledge management. Designed around the [PARA method](https://fortelabs.com/blog/para/) but works with any Notion database.

Notion's browser extension and mobile app require opening Notion, navigating to a database, and switching context. This captures the idea *before* any of that — no app switch, no loading screen, no authentication, works in full-screen apps and everywhere on your Mac.

## Contents

- [How it works](#how-it-works)
- [Notion commands](#notion-commands)
- [What you get in Notion](#what-you-get-in-notion)
- [What you need](#what-you-need)
- [Setup](#setup)
- [Configuration](#configuration)
- [Advanced usage](#advanced-usage)
- [PARA integration](#para-integration)
- [Troubleshooting](#troubleshooting)
- [How it's built](#how-its-built)
- [Contributing](#contributing)
- [License](#license)

## How it works

```text
You're deep into a task on deadline...
  ↓
Side thought hits you
  ↓
⌘Space  !idea follow up with vendor about pricing  Return
  ↓
Back on task — the idea is in Notion
```

The idea lands in your Notion database as a new page with Type, Status, and Source properties pre-filled. No context switching. No opening Notion. No losing the thought.

Mid-flow in a Claude Code terminal session — `/simplify` just shipped — a good idea surfaces about running it across the whole codebase. Now is not the time. Copy the thought, hit `!clipidea` in Alfred, and it lands instantly in the Notion Notes\* database, Status = Inbox, ready for the weekly review.

<!-- markdownlint-disable MD033 -->
<p align="center">
  <img src="assets/!clipidea.gif" alt="Demo of !clipidea capturing a mid-session idea into Notion" />
</p>
<!-- markdownlint-enable MD033 -->

## Notion commands

| Command | Input | Use case |
| ------- | ----- | -------- |
| `!idea <text>` | Text typed after keyword | Quick one-liner while working |
| `!ideabox` | Opens a multi-line dialog | Longer thought, multiple lines |
| `!clipidea` | Clipboard contents | Copy a snippet, URL, or quote then capture |
| `!clipidea <title>` | Your title + clipboard as body | Clipboard content with a descriptive title |
| `⌃⇧I` | Global hotkey | Opens Alfred idea capture with `!idea` pre-filled |

## What you get in Notion

Every captured idea creates a database page with:

- **Title** — your idea text (visible in table/list views)
- **Type** — set to "Idea" (distinguishes from notes, meetings, research)
- **Status** — set to "Inbox" (ready for your weekly review)
- **Source** — which command captured it (`Alfred !idea`, `Alfred !clipidea`, `Alfred !ideabox`, or `Manual`)

When `!clipidea` includes a title, the clipboard content becomes the page body — visible when you open the page in Notion.

These four properties make ideas actionable: **Type** distinguishes ideas from meeting notes and research; **Status = Inbox** creates a reviewable backlog for your weekly processing; **Source** reveals your capture patterns over time (web, clipboard, or in-the-moment typing).

## What you need

This guide assumes:

- **macOS** — the script uses Keychain for secure token storage and `osascript` for notifications
- **[Alfred](https://www.alfredapp.com/)** with [Powerpack](https://www.alfredapp.com/powerpack/) — Powerpack is required for custom workflows
- **[Notion](https://www.notion.so/)** account with a database to capture into
- **Terminal** — you'll run a few commands in Terminal (the built-in macOS command line app, found in Applications → Utilities). If you're not familiar with Terminal, the [AI-assisted setup tip](#setup) below is a good option.
- **python3** and **curl** — both are pre-installed on macOS

## Setup

> **Tip:** If you use an AI assistant (Claude, ChatGPT, Copilot, etc.), you can
> paste this README's Setup section into a conversation and ask it to walk you through the
> setup personalized to your specific Notion database. It can help you find your
> data source ID, choose property names, and troubleshoot any issues.

### 1. Create a Notion internal integration

Go to [notion.so/profile/integrations/internal](https://www.notion.so/profile/integrations/internal) and click **"+ New integration"**:

- **Name:** `Alfred Idea Capture` (or whatever you like)
- **Associated workspace:** the workspace containing your target database
- **Capabilities:** Insert content, Read content

Make sure you are creating an **internal** integration — not a public one. Public integrations require OAuth, privacy policies, and other fields you don't need. If you see those fields, you're on the wrong page — look for a tab or URL ending in `/internal`.

Copy the **Internal Integration Secret** (starts with `ntn_`). You'll need it during setup.

### 2. Share your database with the integration

Open your target Notion database, click **⋯** → **Connections** → **Connect to** → select your integration. This grants it permission to create pages in that database.

### 3. Prepare your database schema

The script expects your Notion database to have these properties (names are configurable):

| Property | Notion type | Purpose |
| -------- | ----------- | ------- |
| Title | Title | The idea text (every Notion database has one) |
| Type | Select | Categorize the entry (default value: "Idea") |
| Status | Status | Track processing state (default value: "Inbox") |
| Source | Select | How the idea was captured |

> **Inbox** is the entry point for the PARA 2nd brain weekly review — a regular session where you process everything captured that week: link each Notes\* idea to a Project or Area, add context, and advance it to *Draft* (develop further) or *Saved* (file for later). See [PARA integration](#para-integration).

**Source property options to create:**

| Option | Color | Set by |
| ------ | ----- | ------ |
| `Manual` | default/gray | Notes you create directly in Notion |
| `Alfred !idea` | blue | The `!idea` command |
| `Alfred !clipidea` | purple | The `!clipidea` command |
| `Alfred !ideabox` | green | The `!ideabox` command |

If you use a **PARA Second Brain** template, your Notes\* database likely already has Title, Type (with an "Idea" option), and Status (with "Inbox"). You only need to add the **Source** select property manually.

\* Tiago Forte's PARA Second Brain templates name the capture database "Notes\*" (with an asterisk) to distinguish it as a dynamic inbox rather than a static archive.

### 4. Find your data source ID

Open your database in Notion and copy the 32-character ID from the URL:

```text
https://www.notion.so/1234567890abcdef1234567890abcdef
                      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
                      This is your data source ID
```

> **Using PARA or a multi-source database?** The data source ID may differ from the database page ID. Find it via the Notion API (replace with your values from step 1):
>
> ```bash
> curl -s "https://api.notion.com/v1/databases/YOUR_DATABASE_PAGE_ID" \
>   -H "Authorization: Bearer ntn_YOUR_TOKEN" \
>   -H "Notion-Version: 2025-09-03" | python3 -m json.tool | grep -i "data_source"
> ```
>
> Or ask an AI assistant — give it your database URL and token and it can look it up.

### 5. Run setup

Open **Terminal** (Applications → Utilities → Terminal) and run:

```bash
git clone https://github.com/datastone-inc/alfred-notion-idea-capture.git
cd alfred-notion-idea-capture
./setup.sh
```

The setup script will:

- Ask for your data source ID and API token
- Let you customize property names (defaults match PARA)
- Store the token securely in macOS Keychain
- Write config to `~/.alfred-scripts/notion-idea.conf`
- Install the script to `~/.alfred-scripts/notion-idea.sh`

### 6. Test from Terminal

```bash
# Test basic idea capture
~/.alfred-scripts/notion-idea.sh "Test idea from terminal"

# Test with a body
~/.alfred-scripts/notion-idea.sh "Test with body" "This is the detailed body text"

# Test each Source variant
~/.alfred-scripts/notion-idea.sh "Test clipidea source" "" 'Alfred !clipidea'
~/.alfred-scripts/notion-idea.sh "Test ideabox source" "" 'Alfred !ideabox'
```

You should see a macOS notification for each and four new entries in your Notion database, each with a different Source tag. If no notification appears, see [Troubleshooting](#troubleshooting). The ideas will land in Notion regardless of whether the notification shows.

Delete the test entries when you're satisfied everything works.

### 7. Set up Alfred workflows

Open Alfred Preferences → **Workflows** → **+** → **Blank Workflow**:

- **Name:** `Notion Idea Capture`
- **Bundle ID:** `com.<your-name>.notion-ideas` — this is just an arbitrary unique identifier that Alfred uses internally to distinguish workflows. Replace `<your-name>` with your name, domain, or anything unique (e.g., `com.janedoe.notion-ideas`).

Alfred saves workflows automatically — there's no manual save step.

![Alfred workflow canvas showing all triggers connected to Run Script nodes](assets/alfred-canvas.png)

Then add the triggers below. For each trigger:

1. Right-click the workflow canvas → **Inputs** → add a **Keyword** (or **Hotkey**) node
2. Right-click the canvas again → **Actions** → add a **Run Script** node
3. Connect them: click the small nub on the right edge of the Input node and drag it to the Run Script node
4. In the Run Script node, set Language to `/bin/bash` and paste the script into the **Script** field

#### Trigger: `!idea <text>`

**Keyword** node:

- Keyword: `!idea`
- Argument: **Required**

**Run Script** — paste into the Script field:

```bash
~/.alfred-scripts/notion-idea.sh "{query}" "" 'Alfred !idea'
```

#### Trigger: `!ideabox` (multi-line dialog)

**Keyword** node:

- Keyword: `!ideabox`
- Argument: **No Argument**

**Run Script** — paste this entire block into the Script field. It opens a native macOS dialog for multi-line input. The first line becomes the page title; any additional lines become the page body:

```bash
INPUT=$(osascript <<'APPLESCRIPT'
tell application "Alfred 5"
  activate
end tell
set dialogResult to display dialog "Capture idea:" default answer linefeed & linefeed & linefeed with title "Idea Capture" buttons {"Cancel", "Capture"} default button "Capture"
return text returned of dialogResult
APPLESCRIPT
)

if [[ -z "$INPUT" ]]; then
  exit 0
fi

TITLE=$(echo "$INPUT" | head -1)
BODY=$(echo "$INPUT" | tail -n +2 | sed '/^$/d')

if [[ -n "$BODY" ]]; then
  ~/.alfred-scripts/notion-idea.sh "$TITLE" "$BODY" 'Alfred !ideabox'
else
  ~/.alfred-scripts/notion-idea.sh "$TITLE" "" 'Alfred !ideabox'
fi
```

If you use Alfred 4, change `tell application "Alfred 5"` to `tell application "Alfred 4"`.

#### Trigger: `!clipidea` (clipboard capture)

**Keyword** node:

- Keyword: `!clipidea`
- Argument: **Optional**

**Run Script** — paste into the Script field:

```bash
CLIP=$(pbpaste)
QUERY="{query}"

if [[ -n "$QUERY" ]]; then
  ~/.alfred-scripts/notion-idea.sh "$QUERY" "$CLIP" 'Alfred !clipidea'
else
  TITLE=$(echo "$CLIP" | head -1 | cut -c1-80)
  if [[ ${#CLIP} -gt 80 ]]; then
    ~/.alfred-scripts/notion-idea.sh "$TITLE" "$CLIP" 'Alfred !clipidea'
  else
    ~/.alfred-scripts/notion-idea.sh "$TITLE" "" 'Alfred !clipidea'
  fi
fi
```

#### Trigger: `⌃⇧I` global hotkey (optional)

**Hotkey** node → set to `⌃⇧I` (or any shortcut you prefer), then connect to an action that **Shows Alfred** with the keyword pre-filled as `!idea` (include a trailing space so the cursor is ready to type immediately). This lets you hit the hotkey and immediately start typing your idea.

## Configuration

All configuration lives in `~/.alfred-scripts/notion-idea.conf`, right next to the script. The API token is stored separately in macOS Keychain (not in the config file). The `config.example` file in this repo documents all available options with inline comments.

### Config reference

```bash
# Notion data source ID (the table inside your database container)
DATA_SOURCE_ID="your-data-source-id-here"

# macOS Keychain lookup keys
KEYCHAIN_ACCOUNT="notion-alfred"
KEYCHAIN_SERVICE="notion-alfred-token"

# Database property names — change these to match your database
PROP_TITLE="Title"           # The title property (every database has one)
PROP_TYPE="Type"             # Select property for entry type
PROP_TYPE_VALUE="Idea"       # Value to set for Type
PROP_SOURCE="Source"         # Select property for capture source
PROP_STATUS="Status"         # Status property
PROP_STATUS_VALUE="Inbox"    # Value to set for Status
```

### Updating your API token

The macOS Keychain won't overwrite an existing entry — `add-generic-password` will silently fail. You must delete the old entry first:

```bash
security delete-generic-password -a "notion-alfred" -s "notion-alfred-token"
security add-generic-password -a "notion-alfred" -s "notion-alfred-token" -w "ntn_NEW_TOKEN"
```

Or re-run `./setup.sh` which handles this automatically.

## Advanced usage

### Shell aliases

Add to your `.zshrc` for terminal-based capture:

```bash
alias idea='~/.alfred-scripts/notion-idea.sh'
alias clipidea='~/.alfred-scripts/notion-idea.sh "$(pbpaste | head -1 | cut -c1-80)" "$(pbpaste)" "Alfred !clipidea"'
```

Usage: `idea "follow up with vendor about pricing"`

Note: zsh treats `!` as a history expansion character in interactive shells. Use single quotes around arguments containing `!`, or add `setopt NO_BANG_HIST` to your `.zshrc`.

## PARA integration

This tool was designed for the [PARA method](https://fortelabs.com/blog/para/) (Projects, Areas, Resources, Archives) — specifically, the **Notes\*** database in a Second Brain setup.

The recommended workflow:

1. **Capture** — ideas land in Notes\* with Status = Inbox, Type = Idea
2. **Weekly review** — process the Inbox in Notion:
   - Link each idea to a **Project** or **Area**
   - Add **Topics** for searchability
   - Move Status to **Draft** (develop further) or **Saved** (keep for later)
3. **Act** — ideas connected to active projects surface when you need them

The Source property lets you track *how* ideas arrive, which is useful for understanding your capture patterns over time.

## Troubleshooting

| Issue | Fix |
| ----- | --- |
| "config not found" | Run `./setup.sh` or copy `config.example` to `~/.alfred-scripts/notion-idea.conf` |
| "Notion token not found" | Re-run `./setup.sh` or manually add the token to Keychain |
| "Could not find database" | Ensure the integration is connected to your database (⋯ → Connections) |
| "Validation error" for Status | Your Status property uses different option names — update `PROP_STATUS_VALUE` in config |
| `zsh: event not found: !idea` | Use single quotes around arguments containing `!`, or add `setopt NO_BANG_HIST` to `.zshrc` |
| `Permission denied` running the script | Run `chmod +x ~/.alfred-scripts/notion-idea.sh` |
| `python3: command not found` | Install Xcode Command Line Tools: `xcode-select --install` |
| No macOS notification | Requires a one-time permission grant on macOS Sequoia+ — see note below |
| Alfred shows literal `{query}` | In Alfred's Run Script action, check the "with input as" dropdown is set to **{query}** |

### macOS notification permission (Sequoia and later)

On macOS Sequoia and later, `display notification` via Terminal may not work until you grant permission through Script Editor:

1. Open **Script Editor** (⌘Space → type "Script Editor")
2. Type `display notification "Hello" with title "Test"` and click ▶ Run
3. Accept the notification permission prompt when macOS asks

After that, notifications from both Terminal and Alfred should work. Also check that **Alfred** is enabled in System Settings → Notifications.

## How it's built

- **Shell script** (`notion-idea.sh`) calls the [Notion API](https://developers.notion.com/) directly via `curl`
- **macOS Keychain** stores the API token securely (no plaintext files)
- **Notion API 2025-09-03** uses `data_source_id` for future-proof multi-source database support
- **AppleScript** provides macOS notifications and the multi-line dialog for `!ideabox`
- **python3** handles JSON escaping of user input (special characters, quotes, newlines)
- **No external dependencies** — only `python3` and `curl`, both pre-installed on macOS; no `pip install`, `npm install`, or package managers required

## Contributing

PRs are welcome. For significant changes, open an issue first to discuss the approach.

To test changes, run the script directly from Terminal (see [Step 6: Test from Terminal](#setup)) before wiring it up in Alfred.

## License

[MIT](LICENSE)

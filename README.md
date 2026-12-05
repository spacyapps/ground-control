<p align="center">
  <img src="docs/images/app-icon.png" alt="" width="104" height="104">
</p>
<h1 align="center">Ground Control</h1>

<p align="center">
  <strong>Mission control for every AI agent you're running — and one click to jump to it.</strong>
</p>

<p align="center">
  <img alt="License AGPL-3.0-or-later" src="https://img.shields.io/badge/license-AGPL--3.0--or--later-blue">
  <img alt="macOS 13+" src="https://img.shields.io/badge/macOS-13%2B-111111">
  <img alt="Swift 5.9" src="https://img.shields.io/badge/Swift-5.9-F05138">
  <img alt="No third-party dependencies" src="https://img.shields.io/badge/dependencies-none-2ea44f">
  <img alt="Version 0.8.0" src="https://img.shields.io/badge/version-0.8.0-blue">
</p>

## The desktop this is for those with...

Any number of terminals, each running something, scattered across more than one
Desktop. One of them is waiting on your approval. You don't know which one.

> *"I waste time checking whether my session is done, or waiting on me."*

You start an agent so you can go do something else. Then it needs a decision,
and you're caught between two ways of losing:

- **You don't check.** It sits blocked for twenty minutes, waiting on one word.
- **You do check.** Every check is a context switch away from whatever you moved
  on to — and most turn up nothing.

**The cost was never the waiting. It was the checking.**

Ground Control floats above all of it — one row per agent, on every Desktop at
once. See an update, tap the row, land in the terminal that wants you.

<div align="center">

<img src="docs/images/the-desk.gif" alt="Two Desktops side by side. Desktop 1 holds a Mail window and two terminals, Desktop 2 holds a third. The Ground Control panel stands to the right, spanning both, listing Terminal 1, Terminal 2 and Terminal 5 with the Desktop each is on. A dashed line connects the highlighted row to its window, moving between all three in turn — including Terminal 2, which is red and buried under Mail until it is the one selected" width="900">

</div>

And this is the panel itself, up close:

<div align="center">

<img src="docs/images/gc-default.png" alt="The Ground Control panel: three rows under a green title-bar analyser — a working session with a gear avatar, a Grok Bot group, and a finished one with a sleeping-moon avatar" width="900">

</div>

That's the default look. The whole thing is a theme, though — a drop-in folder of
images and JSON — so it can look like this instead:

<div align="center">

https://github.com/user-attachments/assets/adfacf3a-ce9b-4c9b-a915-0e2d8dc0865f

</div>

# How

- **A row per session** — name, what it's doing now, and a dot that turns
  **red** the moment it's blocked and needs you.
- **What it left running** — subagents nest under their session, and a shell
  still going after the turn ends (a build, a bake) gets its own row, marked **S**.
- **One click to the terminal** — the exact tab in Terminal and iTerm2, the app
  itself for VS Code, Cursor, Warp, Ghostty and WezTerm.
- **A menu-bar icon** that badges the instant anything needs you.
- **Skinnable, WinAmp-style** — swap the whole look in seconds.
- **Runs on the CLIs you already use** — Claude Code, Grok CLI and OpenAI
  Codex today, opencode and Cursor covered too. → **[full compatibility, tested
  on real sessions](#what-it-works-with)**

# See it in action

**Click a row, land on its terminal** — the exact tab, or the owning app for
editors that can't be scripted.

<div align="center">

https://github.com/user-attachments/assets/357f529c-eca2-4884-b8e6-a7bdfc86a880

</div>

**Swap the entire look.** Themes are drop-in folders of images and JSON — even
the title-bar analyser's motion is a theme's to change.

<div align="center">

https://github.com/user-attachments/assets/a87cbf31-a39c-42ff-90a2-5e7d01f4cc72

</div>

**Make your own without writing JSON.** Answer a handful of rough questions —
character, mood, style — and **Create a Theme** writes the prompt. Paste it into
any image-capable LLM; it draws the four faces and the frame, and you drop the
folder in.

<p align="center">
  <img src="docs/images/theme-builder.png" alt="The Create a Theme window: a few fields, then Copy Part 1 / Copy Part 2 buttons" width="480">
</p>

More video — the analyser, resizing, the whole theme flow — is on the
[SpacyApps page](https://www.spacyapps.com/apps/ground-control).

# Make it yours

- The station is one folder — swap it for a unicorn, an aquarium, or something
  nobody's drawn yet.
- A theme is a folder you can hand to a friend.
- **Create a Theme** writes the prompt; you don't have to draw at all.
- More on the way.

> **Running a dozen agents should feel like mission control, not inbox triage —
> and it's allowed to be fun.**

# Install (non-developers)

## 1. Install the app

- **[Download the `.dmg`](https://github.com/spacyapps/ground-control/releases/latest)**
  from the latest release, open it, and drag **Ground Control** into
  Applications. That's it.
- Trouble with the `.dmg` on your Mac? The same release has a `.zip` — unzip
  it and drag the app into Applications instead.
- It is signed with a Developer ID and notarised by Apple, so it opens on an
  ordinary double-click — no right-click, no trip to System Settings. macOS
  asks "are you sure you want to open it?" the first time, as it does for
  anything downloaded from the internet. Click Open; it does not ask again.

![Drag GroundControl.app into Applications](docs/images/install-1-drag-to-applications.png)

## 2. Connect your agent

The panel stays empty until an agent reports in. Either run:

```bash
/Applications/GroundControl.app/Contents/Resources/install-hooks.sh
```

…or click the menu-bar icon and open **Hooks** — a switch per agent, and a line
under each saying whether anything has arrived from it yet.

![The menu-bar icon's Hooks submenu: three switches — Hooks ("working — last seen 26s ago"), opencode and Codex — each with a line underneath saying what it covers and whether anything has arrived, above a grey list of what the install reaches and what it cannot](docs/images/install-2-enable-hooks.png)

- **Run it once.** Later versions of the app keep the installed emitter up to
  date on their own.
- It **merges** into `~/.claude/settings.json` — hooks you already have keep
  working — and backs the file up first.
- One install covers **Claude Code**, **Grok CLI**, and **Claude for Desktop**
  (its Code tab bundles Claude Code).
- Using **Cursor**? It also writes `~/.cursor/hooks.json` — **restart Cursor**
  afterwards. Nothing else needs restarting.
- Using **OpenAI Codex**? It writes `~/.codex/config.toml` too, and Codex is
  the one CLI that asks permission to run hooks at all: **start `codex` once
  and accept the trust prompt**. Until you do it runs none of them, and no
  Codex row will ever appear. The prompt only shows in interactive `codex`,
  never in `codex exec`.

## 3. Start a session

- Open a **new** terminal — a CLI that was already running has not loaded the
  hooks.
- Start Claude Code, Grok CLI or Codex. A row appears the moment it does
  anything.

![A session appears in the panel](docs/images/install-3-a-session-appears.png)

- **Click a row** to jump to its terminal — the exact tab in Terminal and
  iTerm2, the app itself for VS Code, Warp, Ghostty and WezTerm.
- **Rows nest.** Open a row's ▶ to see what it started. Each child row's mark
  says what it is:

  | Mark | Child row |
  |---|---|
  | **●** | a subagent the session spawned — it turns its parent to working while it runs |
  | **S** | a shell (or Monitor script) still running in the background after the turn ended — a build, a bake, a dev server |
  | **H** | one of Claude Code's own helper agents (suggested prompts, recaps) — hidden unless you turn on *Show Claude Code's internal agents* in Settings |

  The parent counts them apart: *"2 subagents · 1 shell"*. Background shells
  are Claude Code only.
- The **menu-bar icon** toggles the panel and opens Settings, where you pick a
  theme. **Theme → Open Themes Folder…** is where your own themes go.

## Optional: a context meter (Claude Code)

A small meter under a Claude row's text that fills as that session's context
window fills, and turns red near the top. It needs a Claude Code that supports
mods, and it works for Claude Code only — no hook carries the figure, so a
small mod reports it.

<img src="docs/images/context-meter.png" alt="A Claude row in the panel with the context meter under its text: a thin pale-green bar filled about 30% of the way across" width="600">

Add one line to the `env` block of `~/.claude/settings.json`, then restart
Claude Code:

```json
"env": { "CLAUDE_CODE_PLUGIN_DIRS": "/Applications/GroundControl.app/Contents/Resources/Mods/context-meter" }
```

If you already have an `env` block, add just that key to it. Details and the
design are in [docs/CONTEXT-METER.md](docs/CONTEXT-METER.md).

## Stay updated

Ground Control never checks for updates itself, because the app makes no
network connections at all. **Check for Updates ↗** in the menu and in
Settings opens the latest release in your browser. Compare its version with
the one shown in Settings.

To hear about a new release when it comes out:

- **On GitHub**: on this repository's page, choose **Watch ▾ → Custom →
  Releases → Apply**. You'll get a notification with the release notes each
  time a version is published.
- **In a feed reader**: subscribe to
  `https://github.com/spacyapps/ground-control/releases.atom`. No account
  needed.

## Nothing showing up?

- Open the **Hooks** submenu — the line under each agent says whether anything
  has arrived. "nothing received yet" means the CLI is not calling the emitter.
- Was the terminal opened *after* you ran the installer? Hooks load at startup.
- A click opening **Finder** instead of your terminal means the hooks predate
  that support — re-run the installer.
- Hooks are never allowed to interrupt your agent, so `cc-notify` fails silently
  by design. `docs/LIMITATIONS.md` covers what that can hide.

---

*Everything below is for building from source and the technical detail.
0.8.0 — the app is built and notarised, and the hook side is verified against
live payloads from Claude Code, Grok CLI, Cursor, opencode and Codex.
`docs/SPEC.md` is the event contract, `docs/STRUCTURE.md` the code layout,
`docs/LIMITATIONS.md` what is proven versus merely believed.*

# Build (from source)

```bash
swift build
swift run GroundControl
```

Requires macOS 13+ and Swift 5.9+. **No third-party dependencies** — the app
imports only AppKit, AVFoundation, Foundation and os. Linting uses the
standalone `swiftlint` binary (`brew install swiftlint`).

Works fine — but the [`.dmg`](https://github.com/spacyapps/ground-control/releases/latest)
is faster, and more fun :)

# What it works with

Every row below was tested on a real session, not inferred. **Last tested** is
the date and the version it was tested against; `docs/LIMITATIONS.md` says how,
and what is still unknown.

## Agents

| Agent | Rows | Turns red | Last tested | What we found |
|---|---|---|---|---|
| **Claude Code** | yes, subagents grouped | **yes** | 2026-11-21 · 2.1.330 | • 2.1.330 rechecked (2026-11-21): hook payload probe unchanged; background shells seen live as **S** rows<br>• 2.1.301 rechecked (2026-10-15): hook payloads, `SessionEnd` clearing the row, background sessions and Terminal.app rendering all unchanged, and the red alarm still fires<br>• red end to end: a blocked session went red, the click landed on its tab, the alarm cleared (2026-08-12); a question turns it red even in auto mode (2026-09-30)<br>• subagents nest under their parent **while they run**, showing their own tool calls — `SubagentStart` fires as of 2.1.286; up to 2.1.277 only the finish did<br>• its own internal agents fire that event too and are hidden by a heuristic (empty `agent_type`); `defaults write com.spacyapps.groundcontrol showsInternalAgents -bool YES` shows them, marked **H**<br>• background shells still running after a turn get a child row marked **S**, from the `background_tasks` list on each `Stop` (2.1.330, 2026-11-21) |
| **Grok CLI** | yes, subagents grouped | **yes** — input prompts only | 2026-10-02 · 1.0.46 | • `elicitation_dialog` turns a row red carrying the question itself, e.g. a user-controlled selection list (2026-08-19)<br>• a question asked in **prose** still reads "done" — no event tells the two apart<br>• reads `~/.claude/settings.json` by design, so one install covers Claude Code and Grok<br>• `spawn_subagent` fires no hook; subagents are grouped by reading a file Grok writes for itself |
| **Grok Bot** | yes, bots grouped and named | **yes** again, for approvals | 2026-09-23 · 0.58.0 | • one collapsible group, one row per bot, plus the bots another bot wakes<br>• **the alarm works again as of 0.58.0.** `awaitingUserResponse` was null through every test from August on, then started carrying a real block: a local-command approval, with the command written out. The row turns red, says which command wants approving, and clears the instant you answer · 2026-09-23<br>• **a decision card still does not show.** v4 dropped the field that one lived in, so a card — or a question typed in prose — remains invisible. An approval is not<br>• **working is readable**: a bot owes you a reply, or spoke in the last minute. Its name brightens, so the state reads without hunting for the dot<br>• runs in xAI's cloud and fires no local hooks — all of this comes from an undocumented cache, which is why a format change could silence it |
| **OpenAI Codex CLI** | yes, sub-agents grouped | **yes** | 2026-09-11 · 0.154.0 | • `PermissionRequest` turned a row red carrying Codex's own sentence — "May I enable network access to fetch headers from…" — and `PostToolUse` cleared it on reply<br>• its hooks speak Claude's dialect, so one emitter covers both<br>• sub-agents fire `SubagentStart` *before* they run, and are named from their own transcripts<br>• **needs a one-time trust prompt**: start `codex` once after installing and accept it, or no hooks run at all |
| **opencode** | yes | **yes** | 2026-09-11 · 1.18.27 | • `permission.asked` carried "List files with details in current directory"; the row went red and cleared on reply (2026-08-19)<br>• a plugin rather than hooks — opencode runs no script on an event<br>• prose questions read "done", the same gap Grok CLI has<br>• tested against a fully local model (Qwen3.5 via `mlx_lm.server`), no cloud in the loop |
| **Cursor's own agent** (Composer) | yes | **no** | 2026-08-14 | • fires no hook while waiting for approval, so a blocked chat looks busy<br>• Cursor's docs list no waiting-or-blocked event; it is an open feature request |
| **Claude for Desktop** — Code tab | yes | **yes** | 2026-09-20 | • bundles its own Claude Code and spawns it as a child, so hooks run normally<br>• **a click opens that conversation**, not just the app — it answers a `claude://` link, and the id is read from a file it writes for itself (2026-09-20)<br>• falls back to raising the app whenever that id cannot be found |
| **Claude for Desktop** — cloud session | **no** | no | 2026-09-23 | • a "cloud session" (their term, run by Claude Code Remote) clones your repo into a container Anthropic manages — nothing executes on your Mac, so no hooks run<br>• the desktop app keeps **no local record** of it either: its session store held only local sessions, and nothing on disk named the cloud one<br>• unlike Grok Bot, there is no cache to read. Seeing it would mean asking claude.ai over the network, and this app has no network code |
| **Claude for Desktop** — Home tab | **no** | no | 2026-08-22 | • ordinary chat in Electron; no process is spawned, so there is nothing to hook<br>• nothing to miss either — a chat cannot block you unnoticed |
| **Xcode's Claude Agent** | **no** | no | 2026-08-19 · Xcode 26 | • it *is* Claude Code, and can see both the config and the emitter<br>• it runs as `sdk-cli`, and that entrypoint does not execute hooks. Nothing on this side can change that |

## Terminals

Any agent running in a terminal is covered by that agent's row — the terminal
needs no integration of its own. Clicking a row jumps to the exact tab where the
terminal can be scripted, and raises the app otherwise.

| Terminal | Jump lands on | How we know |
|---|---|---|
| **Terminal.app** | the exact tab | clicked a row, landed on the right tab · 2026-08-10 |
| **iTerm2** | the exact tab | tty resolved across three sessions in two panes · 2026-08-12 |
| **VS Code** | the app | session with no tty at all; clicking raised the editor · 2026-08-12 |
| **Cursor** (its terminal) | the app | row appeared, went red for a permission prompt, click raised Cursor · 2026-08-14 |
| **Warp · Ghostty · WezTerm** | the app | same path as VS Code — outermost `.app` from the process tree |

**The pattern, for anything not listed.** An agent that runs a command on its own
events can be supported; one that does not, cannot. An editor's built-in chat is
usually the second kind — Composer and Xcode's agent both are, in different ways.

See `docs/SPEC.md` §3 for the event contract, `docs/HOOK-PAYLOADS.md` for the
measured payloads it is built on, `docs/ARCHITECTURE.md` for how a hook event
becomes a row, and `docs/LIMITATIONS.md` for what is proven
versus merely believed.

# Themes

**Fun is a feature.** Every other menu-bar utility assumes you want it to look
like everything else; this one is WinAmp-skinnable instead — copy
`Themes/default/` and edit `theme.json`. Everything is optional — the app
fills in defaults.

`Themes/spacyAppsLunarAvatar/` is a complete example: per-state avatars, a
shaped window whose antennae extend past the panel edge, and its own matrix
messages. Full guide: `docs/THEMING.md`.

A skin can go **behind** the rows or **in front of** them (`window.overlay`),
which is how a picture frame overlaps its own contents. Artwork arrives from
image models without usable alpha, so `removeBackground` chroma-keys it at load
and suppresses the rim the key leaves behind. The ✕ and ↔ marks always draw
above the skin, so no theme can hide the only ways to close and resize the
panel.

The title-bar analyser can run a theme's own bar-height formula
(`matrix.shape`). Preview one in the terminal without launching the app:

```
swift run matrix-preview "0.5 + 0.5*sin(pos*7 - phase*2)"
```

# How it works

Claude Code hooks call a small script (`Scripts/cc-notify`) that writes one
`.jsonl` file per session into a temp folder, named by the session's id. The
app watches that folder — **file exists ⇔ row exists** — and shows the last
line of each file as that session's current state. Files untouched for 24h are
purged automatically.

Rows show what Claude actually said, not a generic status: the `Stop` hook
hands over the full assistant message, and `Notification` carries the real
"waiting for you" text.

```bash
./Scripts/install-hooks.sh    # installs cc-notify + merges into ~/.claude/settings.json
```

It **merges** — existing hooks on the same events keep working — and backs up
your settings first. Hooks take effect immediately; no restart.

# The one feature we built, proved, and then deleted

The obvious next step was answering an agent from your phone. *Approve* or *deny*
is the easy half. But approve and deny aren't what you actually need to send —
you need words: *use Postgres, not SQLite.* The only route to words was scripting
your terminal directly.

We built that. It works.

Which is exactly where it stops. Anything that can type into your terminal is a
remote-execution capability, and a relay in that path turns one compromised
server into every Mac connected to it. A *yes* tapped on a lock screen isn't the
same *yes* — you can't see the working directory, the diff, or what the last
three approvals already unlocked, and approvals chain.

**No relay was ever built.** The app's `TerminalFocuser` only ever *navigates* —
it brings a window forward. It cannot type, run a command, or do damage if it
misfires. If you want remote answering, Claude Code ships it natively now, with a
better security model than we could have justified building.

> Finding out you can do something is not the same as finding a reason to.

# Uninstall

Click the menu-bar icon, open **Hooks**, and turn the agents off — or run
`~/.groundcontrol/bin/uninstall-hooks.sh`, which is kept there so it still works
after the app is gone. It takes the `cc-notify` entries out of
`~/.claude/settings.json` (a dated backup sits beside it). The emitter and
uninstaller live in `~/.groundcontrol/bin/`; session files sit in a temp folder
and clear themselves. Themes are in
`~/Library/Application Support/GroundControl/Themes/`.

# License

AGPL-3.0-or-later — see `LICENSE`.

- Use it, study it, change it, share it — including commercially.
- Distribute it and you must pass on the same freedoms, with source, under the
  same licence.
- **Affero adds the network case:** run a modified version as a service and its
  users must be offered the source. The app itself makes no network connections,
  so this only ever applies to something built on top of it.
- **Themes are not covered.** They are plain folders of images and JSON, not a
  derivative of the code. Artwork carries whatever licence its author gives it —
  ask whoever made a theme before redistributing it.
- **The name and the artwork are reserved.** "Ground Control", "SpacyApps", and
  the theme characters are SpacyApps trademarks. The theme images are
  generated with Grok Imagine and then edited, selected and arranged by hand;
  SpacyApps claims that human work and does not permit redistribution. A fork
  ships under its own name and its own art — see
  `TRADEMARK.md`.
- **Need different terms for your organization?** Copyright is held by one
  person specifically so this is possible — email spacyapps@gmail.com to ask.

# Contributions

- **Not accepting code** — no pull requests, patches, or pasted snippets.
- **Bug reports, feature requests and themes are very welcome.** The most
  useful thing you can send is a clear description of what happened.
- Found a fix? Describe the problem and it will get written.
- Why: one merged contribution means the licence can never change again without
  tracking that person down for permission. Keeping sole copyright is what
  makes it possible to offer this under other terms later.

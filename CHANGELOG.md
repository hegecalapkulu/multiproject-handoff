# Changelog

## Unreleased

- **Fewer false broken links:** the settings check no longer reports example links: links inside code (`` `[[daily/YYYY-MM-DD]]` ``), in HTML comments, in template files, or with placeholders (`YYYY`, `...`, `<name>`); links with encoded spaces (`My%20Note.md`) are read correctly. Found by adopting two real Obsidian projects.

## 0.9.0 (2026-12-02)

Seven improvements from using mph on a real content project (a video channel) for a week.

- **Project-only install that keeps its word:** `./install.sh --project DIR` now writes nothing outside the project. Skills go to each tool's own project folder (`.claude/skills/` for Claude Code, `.gemini/skills/`, `.agents/skills/`); it asks for `--tool` instead of guessing. Nothing goes to `~/.handoff/` (unless that folder already exists, where the project is remembered so `--update` and `--uninstall` find it). Without `~/.handoff/`, profiles stay per project.
- **Content and media projects:** setup counts media and asks once whether it goes into git (default for content projects: files over 5 MB stay out), keeps render and build folders out, and suggests a content check when there are no tests. The handoff asks before committing a file over 50 MB or more than 20 MB of media, so a push never fails halfway (GitHub refuses files over 100 MB). New made-up example: `cooking-channel`.
- **Settings that stay true:** the scanner reports `PROJECT.md` paths that no longer exist, a missing check command although build or test files appeared, and broken links (also links elsewhere in an Obsidian vault that point into the project). Resume and handoff offer the fix in one line; after a decision, the handoff compares it with `## About`. Nothing changes without a yes.
- **Living next to another skill system:** setup finds skills that are not ours but do the same jobs and asks once: only mph, only the others, or both. "Only mph" adds a marked routing block to the project's `CLAUDE.md`/`AGENTS.md` (removed by `--uninstall --project`) and never edits the other system. The long-conversation note suggests `mph-handoff` inside mph projects and your own command elsewhere. The handoff warns when the other system's notes changed the same day.
- **Lessons module** ("what we won't do again"): kinds of work map to lesson files; their fixed rules are read before that kind of work starts, in every tool. The handoff offers to log an unwanted result, turns a repeated lesson into a fixed rule, and can move a rule seen in two projects to `~/.handoff/lessons.md`. Off by default; setup proposes it for content projects.
- **Project day:** `## Time` in `PROJECT.md` sets the timezone (IANA name) and when the day starts (default 05:00). All dates use the project day, so a session that runs past midnight logs into the day it started, and a cloud session on UTC does not shift dates.
- **Moving folders:** on request, setup plans a move on one screen (inside and outside links), moves with `git mv`, updates paths and links together and verifies 0 broken links. `mph-obsidian-map` can repair broken links.
- Translations of the README still describe 0.8.1; `check.sh` notes it.

## 0.8.1 (2026-11-27)

- **README in five languages:** English, Español, 中文, Português and Türkçe, linked from a language line at the top of each. Only the README is translated; the detailed docs stay in English. Each translation says the English README is the source and may run ahead of it, and `check.sh` warns (without failing) when a translation is older than the current version.

## 0.8.0 (2026-11-27)

- **Missed handoffs are caught.** If a session ended without `mph-handoff`, the next `mph-resume` notices: commits or unsaved changes in the project folder after the last handoff (or, without git, files changed after the note). The dashboard flags it as **⚠ not handed off**, and on loading the project the agent offers to catch the resume note up from git. The catch-up writes only from commit messages and the diff, marks the note `(caught up from git)` and commits only the notes. Only that project's folder counts, so one repo can hold several projects. Tested in `check.sh`.
- **Handoff reminder** (part of the `mph-guard` hooks, on by default there): after 20 file edits with no handoff in a session, the agent reminds you once, at a natural stopping point, before you close the window. A handoff resets the count. `handoff_reminder_edits` changes the number, `handoff_reminder=off` turns it off. Tested in `check.sh`.
- **README for everyone:** a plain-words opening paragraph, a **Not writing code?** section (thesis, research, writing, client work; git is optional), and a pointer to keeping notes outside a public repo.
- **New example: `thesis`**, a master's thesis with interviews, sources and decisions, no tests and no git setup. `examples/workspace/` now has four projects.
- **Security overview** ([docs/security.md](docs/security.md)): what each part reads, writes and changes, no network, no telemetry, and the honest limits of instructions vs. hooks.
- **Using it in a team** ([docs/team.md](docs/team.md)): what to share, what to keep personal, one resume note per person, and how it sits next to an issue tracker or ADRs.

## 0.7.1 (2026-11-25)

- **Long-conversation note learns your window:** Claude Code records each automatic compaction with the size it happened at. The note now remembers that size per model (on its first run it also looks through recent transcripts for past compactions) and fires at **50%** of it, again at 80%. Different models, plans and settings get their own numbers. Only real "window is full" compactions count, not the app's precomputed early ones, and a learned size never stays below the longest conversation already seen for that model. Until a model has been compacted once, the fixed thresholds apply (500k, 800k). `context_window=<tokens>` in `~/.handoff/guard.conf` states the window outright; `context_hint_auto=off` turns the learning off. Tested in `check.sh` and on real transcripts.

## 0.7.0 (2026-11-25)

- **Long-conversation note starts later:** default thresholds are now 500k and 800k tokens (was 150k / 300k / 600k), for today's 1M-window models. On a 200k-window model, set `context_hint_tokens=150000` in `~/.handoff/guard.conf`.
- **No git? Handoff offers to start it.** In a folder without git, `mph-handoff` adds one line to its plan: start version history so any bad change can be undone (stays on this computer). `yes` sets up git with a safe `.gitignore` (`.env`, `node_modules/`, local profile) and a first commit that leaves out secrets and huge files; `not now` asks again at the next handoff; `never` stops asking. The answer is kept as `Git:` in `PROJECT.md`. Never asked in `quick` mode. Tested in Claude Code (Sonnet) on a project without git: the plan showed the offer as one line; `yes` started git, kept `.env` out of the first commit and recorded `Git: on`.

## 0.6.0 (2026-11-24)

- **Logo:** a thinking meerkat in silhouette, glasses on and a pencil behind its ear, as the plugin icon (`.claude-plugin/icon.png`) and at the top of the README; `docs/logo/make_logo.py` redraws it.
- **Uninstall:** `./install.sh --uninstall` (with `--dry-run` first) removes what was installed by **moving** it to `~/.handoff-removed/<date-time>/`: marked skill folders in every tool, our files in `~/.handoff/`, the guard's entries in `~/.claude/settings.json` and the `AGENTS.md` block, each with a copy kept. Foreign skills and hooks, personal working-style notes and all project notes stay. Steps in the README and `docs/install.md`, with a prompt to let an AI tool do it. Tested in `check.sh`.
- **Forgot to set up?** Any `mph-` command in a folder that is not set up now says so and offers to run `mph-setup-project` first, then carries on (tested in Claude Code with a decision on a fresh project).
- README: **Start here: 3 steps** (install, set up each project, resume/handoff) before the full feature list.
- README demo GIF: a handoff in Claude Code, resumed the next day in Codex. Replies are real outputs from the test sessions, trimmed; `docs/demo/` holds the script to re-record it with `vhs`.
- README and install docs: a ready prompt to paste into any AI tool so it installs multiproject-handoff itself (dry run first, then install after a yes).

## 0.5.0 (2026-11-24)

- **Setup understands before it asks:** on an existing project, `mph-setup-project` first reads it, says in a few lines what it understood, then asks only what the files left open (at most 5 questions, specific to the project, all skippable). Answers go to a new `## About` section in `PROJECT.md` and into a new resume note. Tested in Claude Code on a small bot project: it found the half-done feature on a side branch and asked whether that branch is still current, what comes next, and whether the bot is live.
- **Language choice in setup:** `mph-setup-project` asks for the language of notes and replies (English · Español · 中文 · Português · Türkçe · other), defaulting to the language the user writes in. It is kept as `Language:` in `PROJECT.md` and used whenever a message shows no language. Tested in Claude Code: a Turkish request got a Turkish screen with Türkçe as the default.
- README: **tested with Claude Code and Codex**; highly compatible with other tools that read Agent Skills or `AGENTS.md`.
- **Tested across tools:** a handoff written by Claude Code was resumed by Codex (0.172) in the same folder, with the right state and next step, in 3 steps. Fixes from that test: the rules lookup now says plainly that `RULES.md` sits next to `SKILL.md` (Codex looked one folder up), and a bare command such as `mph-resume recipe-app` is answered in the language of the notes (Codex once answered in another language).
- README: use several AI tools on a project **one at a time**.
- **One-line install for Claude Code:** the repo is now a Claude Code plugin marketplace. `/plugin install multiproject-handoff --marketplace hegecalapkulu/multiproject-handoff` installs all 12 skills (no hooks; the guard stays opt-in). Tested with a real session: `/mph-resume` showed the example dashboard in 4 steps, about $0.11.
- **CI:** `scripts/check.sh` runs on every push and pull request (GitHub Actions, Ubuntu and macOS); "tests" badge in the README.

## 0.4.0 (2026-11-24)

- **Model advice** (part of the `mph-guard` hooks, on by default there): before a clearly simple, mechanical **and large** task on a large model (many files, long texts; small tasks are just done), the agent offers once to switch to a lighter one, with the exact command for the tool. The user decides; nothing is switched or delegated silently; it stays quiet if the agent can't tell which model it is. "Don't ask again" turns it off.
- **Long-conversation note:** thresholds raised to 150k / 300k / 600k tokens; the suggested command is configurable (`context_hint_command`). Tested live in Claude Code.

## 0.3.0 (2026-11-24)

- **Cheaper sessions, same information.** `mph-scan.py` (read-only, standard library) gathers in one call what used to take many steps: the dashboard, a project's load bundle, and the git facts for a handoff. It understands Turkish and English dates, paths with spaces and adopted files. Measured on a real Obsidian vault (copy, Claude Code, Sonnet): dashboard **12 → 3 steps, $0.20 → $0.10**; resume **3 steps, $0.12**.
- Skills read the rules file directly, read and edit several files in one step, and **search the notes before saying they don't know**.
- **Long-conversation hint** (`guard/mph-context.py`, part of `mph-guard`): suggests `mph-handoff` + a new session once when the conversation crosses 120k / 250k / 500k tokens.
- From testing on a real vault: adoption proposes the Obsidian module off; existing settings notes are linked with `Also follow:`; the user's own rules count as a yes; handoff asks approvals inside the plan and sticks to it; labels in the user's language.
- Windows: installer via Git Bash or WSL; `python` where `python3` is missing.

## 0.2.0 (2026-11-24)

- **Adopt existing notes.** `mph-setup-project` looks around first and maps the notes a project already has (status notes, `TODO.md`, `docs/adr/`, research folders…) where they are; nothing is moved or renamed. Works for a whole folder or Obsidian vault of projects at once, and writes `PROJECTS.md`.
- **Projects are recognized by a marker** on the first line of `PROJECT.md`, not by file names, so unrelated `RESUME.md` files or `notes/` folders are never touched. The notes folder can have any name.
- **One-screen setup** with defaults; asks only what it can't work out.
- **`mph-guard`**: optional Claude Code hook that enforces the safety rules (blocks deleting, history rewrites, reading secrets; asks before commands you name; protected folders), configured in `~/.handoff/guard.conf`. Tests in `scripts/test-guard.py`.
- Example: `landing-page` is now an adopted project with its own `notes/` folder left alone.
- Answers use the user's language, headings included.
- Real-session tests (Claude Code): dashboard, resume, handoff, and adopting an existing project with its own `notes/` folder left untouched.

## 0.1.0 (2026-11-24)

First public release.

- **Core:** `mph-resume` (multi-project dashboard, active project, drift check), `mph-handoff` (facts from git and tests, one-line plan, `quick` mode, cross-project backlog routing), `mph-setup-project`, `mph-decision-log`, `mph-daily-log`, `mph-menu`.
- **Modules:** `mph-knowledge` (topics that grow into folders, knowledge map, "organize notes"), `mph-profile` (per-project working style, promoted to general at two projects, local by default), `mph-suggest-skill` and `mph-suggest-agent` (answers remembered in `SUGGESTIONS.md`), `mph-obsidian-map` (links, tags, map notes, Canvas).
- **Shared rules** in `shared/RULES.md`, copied next to every skill and to `~/.handoff/`, with a fallback search.
- **Installer** for Claude Code, Codex, Gemini CLI, Antigravity, any folder (`--dir`), one project (`--project`) and `AGENTS.md`-based tools (`--agents-md`).
- Three-project example workspace.

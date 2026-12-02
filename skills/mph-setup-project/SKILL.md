---
name: mph-setup-project
description: Set up multiproject-handoff for a project, or adopt the notes a project (or a whole folder or Obsidian vault of projects) already has, without moving or renaming anything. Looks around first, shows what it found and what it proposes in one short screen, asks only what it cannot work out, and writes a marked PROJECT.md. Use when the user says "mph-setup-project", "/mph-setup-project", "set up this project", "adopt my notes", or when another skill finds no project.
---

# mph-setup-project: fit into what is already there

<!-- mph:lookup:start -->
> **Shared rules first.** Read `RULES.md` before anything else. Look for it in this order and stop at the first hit:
> 1. `RULES.md` next to this `SKILL.md`, in the same folder (if this file is `…/mph-resume/SKILL.md`, read `…/mph-resume/RULES.md`, not the parent `skills/` folder; many tools state this folder as the skill's base directory). Read it directly, without searching;
> 2. `~/.handoff/RULES.md`;
> 3. a search of the home folder, a few levels deep (skip `node_modules`, `.git`, `Library`, `AppData`), for a `RULES.md` whose first line contains `multiproject-handoff RULES`.
>
> If it was found by searching, use it and tell the user where, offering to copy it back to `~/.handoff/`. If it is nowhere, say so and suggest re-running `install.sh`. Never guess the rules.
<!-- mph:lookup:end -->

Principle: **the system adapts to the user, not the other way round.** Look first, propose second, write last. One short screen of questions, with good defaults, so setup takes a minute.

## 1. Which mode?

Look at the working folder (and what the user said):

| Situation | Mode |
|---|---|
| A single project, no notes of its own | **new** |
| A single project that already has notes (resume/handoff notes, TODO or backlog, decision records, research, meeting notes, a `docs/` folder…) | **adopt** |
| A folder of several projects (a code folder, an Obsidian vault, a monorepo) | **adopt many**: run *adopt* or *new* per project, then write `PROJECTS.md` |
| A project that already has a marked `PROJECT.md` | already set up → offer to review its settings instead |

Confirm the folder and the mode in one sentence before anything else.

## 2. Look around (read-only, a few seconds)

- `README`, package/build files, `git log --oneline -15` (if git): what the project is, and its check command (tests, lint, build).
- **Existing notes**, by name *and* by content (read only the first lines):
  - resume / handoff / status notes: `HANDOFF.md`, `STATUS.md`, `NOTES.md`, `Devam Notu.md`, `Continue.md`, "where we are"-style notes;
  - backlog: `TODO.md`, `TASKS.md`, `BACKLOG.md`, `Backlog/`, `ROADMAP.md`;
  - decisions: `DECISIONS.md`, `docs/decisions/`, `docs/adr/`, `adr/`, folders named like "Decisions" or "Kararlar";
  - logs: daily/weekly report folders, `CHANGELOG.md` (only as a source, never as the daily log);
  - lessons: files or sections like "lessons", "learnings", "post-mortem", "what went wrong", "dersler": propose them as `## Lessons` and the `lessons` module on;
  - knowledge: `docs/`, `research/`, meeting/interview notes, numbered folders like `02 Research/`;
  - settings that other skills use (a "project settings" note, `AGENTS.md`, `CLAUDE.md`): read, never change.
- **Obsidian:** a `.obsidian/` folder in the working folder, the project or any parent folder means a vault. Hidden folders are skipped by many search tools, so check with `ls -a` on each of those folders.
- **Other skill systems:** look in the skill folders this tool reads (`~/.claude/skills/`, the project's `.claude/skills/`, `~/.codex/skills/`, `~/.agents/skills/`, `~/.gemini/skills/`) for skills that are **not ours** (no `.multiproject-handoff` file, name not starting with `mph-`) and do the same jobs. Read only the `name:` and `description:` lines; look for words like handoff, wrap up, resume, continue, daily log, report, decision, profile, devam notu, devir, günlük, karar. Note which job each one covers (handoff, daily log, decision, profile, suggestions) and which notes it writes (e.g. `Devam Notu.md`).
- **Media:** count images, video and audio (`png jpg jpeg gif webp mp4 mov webm mp3 wav m4a psd`) and video-project files (Remotion `remotion.config.*`, Premiere `.prproj`, DaVinci `.drp`, Final Cut `.fcpbundle`), with their total size, in one command (e.g. `find … | xargs du -ch`), skipping `.git` and `node_modules`. Note folders that hold renders or builds (`out/`, `render/`, `renders/`, `exports/`, `node_modules/`) and whether `.gitignore` already covers them.
- **Name clashes:** if a `notes/` folder or a `PROJECT.md` already exists **without** the marker, it is the user's. Do not write into it; choose another notes folder (`.mph/` by default, or what the user prefers).

## 3. Understand the project, then show one screen

**For an existing project** (code, git history or notes already there; not an empty folder), first build a picture of it from what you read in step 2: what it is and who it is for, where it stands, what seems to come next. Then write down what the files did **not** tell you about the project itself, for example:
- the goal or who it is for, if the README does not say;
- what is finished, what is half done, and what matters most right now;
- anything blocking it, or a decision that is still open;
- which of several folders, branches or notes is the current one, if that is unclear.

Ask only these leftover questions, **at most 5**, each one specific to this project ("The README mentions a mobile app, but there is no mobile code: is it still planned?"), never a generic questionnaire. Skip any question the files already answer. If nothing is left unclear, ask none. Put them on the same screen as the settings, under what you understood, so the user answers everything at once and can skip any question.


Show what you found and what you propose, in this shape (adapt the wording to the user's language):

```
🧭 recipe-app: Next.js app, tests with `npm test`, git repo.

Found notes, I'd use them where they are (nothing moves or gets renamed):
  resume note  → docs/STATUS.md
  backlog      → TODO.md
  decisions    → docs/adr/            (ADR files, kept as they are)
  knowledge    → docs/research/
New, in .mph/ (notes/ is already used for something else):
  PROJECT.md (settings) · daily/ · SUGGESTIONS.md

What I understood: a recipe app with ingredient search (done) and a
shopping list (half done); preview deployed, production not yet.
Before I start, a few things the files didn't tell me (skip any):
  a. TODO.md lists user accounts and offline mode: which comes first?
  b. There are two deploy scripts (deploy.sh, deploy-old.sh): is the old one still used?

A few choices (Enter keeps the default):
  1. Language for notes and replies: 1 English · 2 Español · 3 中文 · 4 Português · 5 Türkçe · 6 other: ___   (default: English)
  2. Modules: knowledge ✓ · profile ✓ · suggestions ✓ · lessons ✗ · obsidian ✗
  3. Push after each handoff? no
  4. Your working-style notes stay on this computer only? yes
  5. Anything I must never do here? (e.g. "never touch dist/")
  6. Safety guard (blocks deleting files, rewriting git history, reading .env)? set up / skip
  7. Media in git (24 images/videos, 38 MB): 1 all · 2 only small, files over 5 MB go to .gitignore · 3 none   (default: 2)
  8. Other skills here do the same jobs (devir ↔ handoff, gunluk-rapor ↔ daily log, karar-kaydi ↔ decisions).
     Which ones run in this project? 1 only mph (recommended) · 2 only the others · 3 both

OK?
```

- **In adopt / adopt many, propose `obsidian` off** even inside a vault, and say why in a few words: it adds a header block and links to many existing notes. The user can switch it on later.
- **Other skills question (8):** ask only if step 2 found skills that do the same jobs; name the pairs. Default 1: two systems writing the same notes give double logs and resume notes that drift apart.
- **Lessons module:** propose it on for content and creative projects (video, design, writing, prompts), where the same mistakes come back, and when lesson-like files were found; off otherwise.
- **Timezone:** read it from the system (`date +%Z`, or the scanner's `project day:` line) and write it under `## Time`. Ask only if the system shows UTC (often a sign of a cloud or sandbox session) or the user works across timezones: add one line to the screen: `9. Timezone for dates: UTC from this machine; yours? (e.g. Europe/Istanbul)`.
- **Media question (7):** ask only if the project has many media files (about 10 or more) or a video-project file; otherwise leave it out. Say the count and total size. For a content project (video, design, audio) default to 2.
- **Only ask what you could not work out.** If there is no Obsidian vault, do not mention Obsidian. If the guard is already set up on this machine, skip the guard question.
- **Language:** always ask, with the default set to the language the user writes in (or, in adopt, the language of their existing notes). Show the five options and "other" exactly as above, each language in its own name; "other" takes any language the user types. In adopt many, ask once for all projects unless the user changes one.
- In **adopt many**, show one compact block per project (found notes + proposal) and let the user accept all, or skip or change single projects.
- The user can correct any line ("decisions are in `01 Kararlar/`").

## 4. Write (after OK)

1. **`PROJECT.md`** in the notes folder, from `templates/PROJECT.md`. **First line: `<!-- mph:project <name> -->`.** If the project already has a settings note for other skills (for example a "project settings" note with a decision map, report rules or a backup command), add a line `- Also follow: <path to it>` at the top of `PROJECT.md`, and copy nothing from it: its rules then apply to every mph skill too. Write the chosen language under `## Language`. Write what you understood and the user's answers to the project questions under `## About` (a few lines; skip questions the user skipped). Fill `## Paths` with the adopted files (paths relative to the notes folder, e.g. `../TODO.md`), `## Modules`, check command, push, "Never" list, and the existing folders as decision and knowledge maps.
2. **Only the files that do not exist yet**, from `templates/`: a resume note if none was adopted (filled from what you learned and the user's answers; "Next steps" left for the user), backlog, decisions, `daily/_template.md`. Never overwrite or move an existing file.
3. **Adopted files keep their format.** Skills write into them following the style they already have (headings, language, numbering), and add only what they need.
4. **Media and builds** (only if question 7 was asked): write the answer under `## Media` in `PROJECT.md` (`- In git: all` / `small (over 5 MB → .gitignore)` / `none`). Append to `.gitignore` (append only; create it if missing): render and build folders that exist and are not ignored yet (`out/`, `render/`, `renders/`, `exports/`, `node_modules/`), always; for `small`, every media file over 5 MB by path; for `none`, the media extensions (`*.mp4`, `*.mov`, `*.wav`…). Files already committed stay in git: say so in one line, never rewrite history. For a content project with no tests, suggest a **content check** for `## Check` instead of leaving it empty, e.g. a single-frame render (`npx remotion still <composition> out/check.png`), "every media file named in the scripts exists", or a broken-link check for a writing project.
5. **Other skill systems** (only if question 8 was asked): write the answer under `## Other skill systems` in `PROJECT.md`, with the pairs and the notes the other system writes:
   ```markdown
   ## Other skill systems
   - Here: only mph   <!-- only mph · only the others · both -->
   - devir → mph-handoff · gunluk-rapor → mph-daily-log · karar-kaydi → mph-decision-log
   - Their notes: `../Devam Notu.md` (mph-handoff warns if it changes)
   ```
   For **only mph**, add a short marked block to the project's `CLAUDE.md` (and `AGENTS.md` if the project has one; create `CLAUDE.md` only if the user uses Claude Code), so any agent routes the other commands to mph:
   ```markdown
   <!-- multiproject-handoff:routing:start -->
   In this project the mph- skills handle sessions: for "devir" use mph-handoff, for "gunluk-rapor" mph-daily-log, for "karar-kaydi" mph-decision-log.
   <!-- multiproject-handoff:routing:end -->
   ```
   Never edit, move or disable the other system's skills or settings files. For **only the others**, mph skills run only when called by name. For **both**, write nothing more.
6. **Profile:** unless the user chose to share it, append `<notes folder>/working-style*.md` to the project's `.gitignore` (append only; create the file if missing).
7. **adopt many:** write `PROJECTS.md` in the parent folder (one line per project; append only if it exists).
8. **Guard:** if the user said "set up", follow the `mph-guard` skill.
9. Commit the new files if the project is a git repo (only the files this skill created or changed).

## 5. Finish

One short report: what was adopted, what was created and where, what was left untouched. Then: "From now on: `mph-resume` to start, `mph-handoff` to end, `mph-menu` for the rest."

## Later: moving or renaming folders

Only when the user asks ("move notes/ to 2-notes/", "rename the decisions folder", "reorganize the folders"). Setup itself never moves anything.

1. **Plan first, one screen:** what moves where; which links change inside the project; which `PROJECT.md` paths change; which files **outside** the project change (in a vault: notes that link into this project, the home or map note; `CLAUDE.md` / `AGENTS.md` paths). Count them: `Moves 3 folders, updates 14 links in 6 notes and 2 outside the project. OK?`
2. **After OK:** move with `git mv` (plain move without git), then update `PROJECT.md` paths, the links inside the project and the outside links in the same step. Only links that point at what moved; nothing else in the user's notes changes.
3. **Check:** run `mph-scan.py load <name>`; its `=== SETTINGS CHECK` must show no missing path and no broken link. Report: `🧭 [name] moved 3 folders, 16 links updated, 0 broken links.` If something is still broken, list it; never claim 0 without running the check.
4. Commit it as one change (`Move notes to 2-notes/`).

Moved by hand (Finder, Obsidian)? `mph-resume` and `mph-handoff` notice it through the settings check and offer to fix the paths and links.

## Rules

- Never move, rename, delete or reformat the user's files on your own. Adopting means **mapping**, not migrating. Moving happens only through "Later: moving or renaming folders", when the user asks.
- Never write into a file or folder that is not mapped in a marked `PROJECT.md`.
- Understand before asking: read first, then ask only what the files left open (at most 5 project questions). Never ask what you could have read.
- Ask at most one screen of questions; everything else has a default the user can change later in `PROJECT.md`.

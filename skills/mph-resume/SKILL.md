---
name: mph-resume
description: Start an AI coding session (any agent) from the project notes instead of from scratch. With several projects it first shows a one-screen dashboard of all of them and asks which one; with one project, or "mph-resume <name>", it goes straight in and loads the resume note, the top of the backlog and the user's working style. Use when the user says "mph-resume", "/mph-resume", "resume", "continue", "where were we" or opens a session to keep working.
---

# mph-resume: start a session from the notes, not from memory

<!-- mph:lookup:start -->
> **Shared rules first.** Read `RULES.md` before anything else. Look for it in this order and stop at the first hit:
> 1. `RULES.md` next to this `SKILL.md`, in the same folder (if this file is `…/mph-resume/SKILL.md`, read `…/mph-resume/RULES.md`, not the parent `skills/` folder; many tools state this folder as the skill's base directory). Read it directly, without searching;
> 2. `~/.handoff/RULES.md`;
> 3. a search of the home folder, a few levels deep (skip `node_modules`, `.git`, `Library`, `AppData`), for a `RULES.md` whose first line contains `multiproject-handoff RULES`.
>
> If it was found by searching, use it and tell the user where, offering to copy it back to `~/.handoff/`. If it is nowhere, say so and suggest re-running `install.sh`. Never guess the rules.
<!-- mph:lookup:end -->

Read as little as possible, but the right things. This skill changes no files itself (a catch-up the user says yes to runs `mph-handoff quick`).

## 1. Which project?

- **`mph-resume <name>`** → the project whose name matches (case-insensitive; a unique prefix is enough). No match → show the dashboard.
- **An active project is already set** in this session → use it (RULES.md §2). Show the dashboard again only if the user asks.
- **Otherwise**, find projects (RULES.md §1):
  - the working folder is a project, or exactly one project is found → use it, and name it in one line;
  - several → show the **dashboard** and wait for the pick;
  - none → this folder is not set up yet: offer to run `mph-setup-project` right now (RULES.md §2, "Nothing set up yet"); on yes, run it and then resume.

### The dashboard

**Fast path:** in the working folder (do not `cd`), run `python3 "<this skill's folder>/mph-scan.py"` (RULES.md §5). One call is enough; do not look for other copies. It prints, for every project, the name, date, days ago, a STALE flag, the first state line and the first Now item. Build the dashboard from that output alone; read files by hand only if the scanner cannot run.

**By hand:** 
For each project read **only**: the marker line and the `## Paths` table of its `PROJECT.md` (to find its resume note and backlog, which may have any name), the first ~15 lines of the resume note, and the first item under `## Now` (or the first open section) of the backlog. Nothing else yet. The name shown is the one in the marker. Sort by "Last updated", newest first:

```
🧭 3 projects

1. recipe-app      updated 1 day ago
   Search works, 41 tests pass; shopping list half done. Now: finish "remove item".
2. landing-page    updated 6 days ago
   Waiting on headline copy from the client. Now: hero section.
3. cli-tool        updated 23 days ago  ⚠ stale
   v0.2 released; next is Windows support. Now: Windows CI runner.

Which one? (number or name)
```

- One line of state, one line of "Now". **All labels in the user's language** ("Şimdi:", "güncellendi", "Hangisi?"); the shape above is only an example.
- **⚠ stale** when the note is older than 14 days (or the number in that project's `PROJECT.md`).
- **⚠ not handed off** when the scanner prints a `since note:` line (work after the last handoff), e.g. `⚠ not handed off: 2 commits`. By hand: in a git repo, commits in the project folder newer than the note.
- No "Last updated" line → "date unknown".

The chosen project becomes the active project.

## 2. Load the project

**Fast path:** run `python3 <this skill's folder>/mph-scan.py load <name>`: one output with everything below (1–5 and 7). Then go straight to step 3.

**By hand** (read these in one step if your tool allows):

1. `notes/PROJECT.md` (settings, maps, modules).
2. The resume note in full (path from `PROJECT.md`; default `RESUME.md` in the notes folder).
3. Only the `## Now` section of `BACKLOG.md`.
4. If the **profile** module is on: `~/.handoff/working-style.md` and the project's `notes/working-style*.md`. Apply them quietly; do not recite them.
5. Note the **knowledge map** and, if the `lessons` module is on, the **lessons map** in `PROJECT.md` (names only; a lesson file's fixed rules are read when that kind of work starts, RULES.md §3). Open a topic file later, only when the work needs it.
6. Quick health check, only if `PROJECT.md` defines one.
7. **Drift check:** in a git repo, if there are commits newer than the note's "Last updated", say so in one line.
8. **Missed handoff:** the scanner prints `=== NOT HANDED OFF` when work happened after the note (commits or unsaved changes in the project folder, or, without git, files changed after the note). By hand: `git log` and `git status` in the code folder, limited to the project folder.

9. **Settings check:** the scanner prints `=== SETTINGS CHECK` when `PROJECT.md` no longer matches the project (a path that is gone, no check command although build or test files now exist, broken links, for example after a folder was moved by hand). By hand: skip this step.

Do **not** read daily logs, decision files, topic files or code now.

## 3. Answer in at most 8 lines

```
🧭 [recipe-app]
Where we are: <1-2 lines>
Tried, didn't work: <if listed>
Open questions: <if any>
Next step: <from the notes>
Continue with that, or something else?
```

**If the last session was not handed off** (step 2.8), add one line before the question, in the user's language:
`⚠ The last session ended without a handoff (2 commits, latest: "Add remove item"). Catch the note up from git first? (yes / no)`
On yes, run `mph-handoff quick` with the git facts as the source (commit messages and the diff, not memory), and add `(caught up from git)` after the date line so the next reader knows it was reconstructed. Then answer as above from the new note. On no, go on with the old note and do not ask again this session.

**If the settings check found something** (step 2.9), add one line, the same way: `⚠ 3 broken links (a folder seems to have moved) and no check command. Fix them? (yes / later)`. On yes, fix only what was listed: correct the paths in `PROJECT.md` and the links (in the notes, and in the vault only links that point into this project), propose the check command and wait for its OK. Report what changed in one line.

(Labels in the user's language.) **Hard limit: 8 lines, no extra paragraphs.** Each field is one line; drop empty fields. If the health check could not run, add at most one short line saying so. Do not explain which files you read or that the working style was loaded; just apply it.

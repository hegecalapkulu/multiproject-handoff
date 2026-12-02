#!/bin/sh
# multiproject-handoff installer. Never deletes anything.
#
#   ./install.sh                     install for every AI tool found on this machine
#   ./install.sh --tool NAME         install for one tool: claude | codex | agents | gemini | antigravity
#   ./install.sh --dir PATH          install into any skills folder you name
#   ./install.sh --project DIR       install inside one project only: skills go to the project's
#                                    own skill folders and nothing is written outside DIR
#   ./install.sh --agents-md DIR     for tools without skill support: copy the skills to
#                                    ~/.handoff/skills and add a short block to DIR/AGENTS.md
#   ./install.sh --update            refresh skills this script installed before
#   ./install.sh --dry-run           show what would happen, change nothing
#   ./install.sh --uninstall         remove it again: moves everything it installed to
#                                    ~/.handoff-removed/ (deletes nothing; add --dry-run first)
set -e

ROOT="$(cd "$(dirname "$0")" && pwd)"
for a in "$@"; do
  if [ "$a" = "--uninstall" ]; then
    PY=python3; command -v python3 >/dev/null 2>&1 || PY=python
    exec "$PY" "$ROOT/scripts/uninstall.py" "$@"
  fi
done
SRC="$ROOT/skills"
MARK=".multiproject-handoff"
TOOL=""; DIR=""; PROJECT=""; AGENTS_DIR=""; UPDATE=0; DRY=0

usage() { sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --tool)      TOOL="$2"; shift 2 ;;
    --dir)       DIR="$2"; shift 2 ;;
    --project)   PROJECT="$(cd "$2" && pwd)"; shift 2 ;;
    --agents-md) AGENTS_DIR="$(cd "$2" && pwd)"; shift 2 ;;
    --update)    UPDATE=1; shift ;;
    --dry-run)   DRY=1; shift ;;
    -h|--help)   usage; exit 0 ;;
    *) echo "unknown option: $1"; usage; exit 1 ;;
  esac
done

# Where each tool reads skills from. Paths change between tool versions:
# if a tool does not see the skills, check its docs and use --dir.
home_dir() {
  case "$1" in
    claude)      echo "$HOME/.claude/skills" ;;
    codex)       echo "$HOME/.codex/skills" ;;
    agents)      echo "$HOME/.agents/skills" ;;
    gemini)      echo "$HOME/.gemini/skills" ;;
    antigravity) echo "$HOME/.gemini/antigravity/skills" ;;
    *) echo "unknown tool: $1 (use claude, codex, agents, gemini, antigravity, or --dir)" >&2; exit 1 ;;
  esac
}
project_dir() {
  case "$1" in
    claude) echo "$PROJECT/.claude/skills" ;;
    gemini) echo "$PROJECT/.gemini/skills" ;;
    *)      echo "$PROJECT/.agents/skills" ;;   # the cross-tool project folder
  esac
}

installed=0; skipped=0
install_to() { # $1 = skills folder
  dest="$1"
  echo "→ $dest"
  [ "$DRY" -eq 1 ] || mkdir -p "$dest"
  for d in "$SRC"/*/; do
    name="$(basename "$d")"; target="$dest/$name"
    if [ -e "$target" ] && [ ! -f "$target/$MARK" ]; then
      echo "  skip   $name  (a different skill with this name is already there)"
      skipped=$((skipped+1)); continue
    fi
    if [ -e "$target" ] && [ "$UPDATE" -eq 0 ]; then
      echo "  skip   $name  (already installed; use --update to refresh)"
      skipped=$((skipped+1)); continue
    fi
    if [ "$DRY" -eq 0 ]; then
      mkdir -p "$target"; cp -R "$d". "$target/"
      echo "installed by multiproject-handoff" > "$target/$MARK"
    fi
    echo "  ok     $name"
    installed=$((installed+1))
  done
}

add_agents_block() { # $1 = folder that gets AGENTS.md
  file="$1/AGENTS.md"
  if [ -f "$file" ] && grep -q "multiproject-handoff:start" "$file"; then
    echo "→ $file already has the multiproject-handoff block (unchanged)"; return
  fi
  echo "→ adding the multiproject-handoff block to $file"
  [ "$DRY" -eq 1 ] && return
  {
    [ -f "$file" ] && echo
    echo "<!-- multiproject-handoff:start -->"
    echo "## Session handoff (multiproject-handoff)"
    echo
    echo "This workspace keeps per-project notes in \`<project>/notes/\`. When the user says one of the"
    echo "words below, read the matching file and follow it step by step:"
    echo
    echo "- \"resume\" / \"where were we\" → \`$HOME/.handoff/skills/mph-resume/SKILL.md\`"
    echo "- \"handoff\" / \"wrap up\" → \`$HOME/.handoff/skills/mph-handoff/SKILL.md\`"
    echo "- \"daily log\" → \`$HOME/.handoff/skills/mph-daily-log/SKILL.md\`"
    echo "- a decision is made → \`$HOME/.handoff/skills/mph-decision-log/SKILL.md\`"
    echo "- \"setup project\" → \`$HOME/.handoff/skills/mph-setup-project/SKILL.md\`"
    echo "- \"suggest skill\" → \`$HOME/.handoff/skills/mph-suggest-skill/SKILL.md\`"
    echo "- \"menu\" → \`$HOME/.handoff/skills/mph-menu/SKILL.md\` (lists all the others)"
    echo
    echo "Before any of them, read \`$HOME/.handoff/RULES.md\`. Never delete files or rewrite git history."
    echo "Model advice: if you know which model you are and it is a large one, before a clearly simple task offer once to switch to a lighter model (the user decides; never switch silently)."
    echo "<!-- multiproject-handoff:end -->"
  } >> "$file"
}

place_rules() { # shared rules at the known address ~/.handoff/RULES.md
  rules="$HOME/.handoff/RULES.md"
  if [ -f "$rules" ] && ! head -1 "$rules" | grep -q "multiproject-handoff RULES"; then
    echo "→ $rules exists and is not ours: left unchanged"; return
  fi
  echo "→ shared rules: $rules"
  [ "$DRY" -eq 1 ] && return
  mkdir -p "$HOME/.handoff"; cp "$ROOT/shared/RULES.md" "$rules"
  # the optional guard script (not registered here; the mph-guard skill does that after asking)
  cp "$ROOT/guard/mph-guard.py" "$HOME/.handoff/mph-guard.py"
  cp "$ROOT/shared/mph-scan.py" "$HOME/.handoff/mph-scan.py"
  cp "$ROOT/guard/mph-context.py" "$HOME/.handoff/mph-context.py"
  echo "→ guard script: $HOME/.handoff/mph-guard.py (inactive until you run mph-guard)"
}

if [ -n "$AGENTS_DIR" ]; then
  install_to "$HOME/.handoff/skills"
  add_agents_block "$AGENTS_DIR"
elif [ -n "$DIR" ]; then
  install_to "$DIR"
elif [ -n "$PROJECT" ]; then
  # Project-only install: the tool's own project folder, chosen from the tools on this
  # machine (or --tool), never a guess; nothing outside the project is written.
  if [ -n "$TOOL" ]; then
    install_to "$(project_dir "$TOOL")"
  else
    found=0; agents_done=0
    if [ -d "$HOME/.claude" ] || [ -d "$PROJECT/.claude" ]; then install_to "$(project_dir claude)"; found=1; fi
    if [ -d "$HOME/.gemini" ] || [ -d "$PROJECT/.gemini" ]; then install_to "$(project_dir gemini)"; found=1; fi
    if [ -d "$HOME/.codex" ] || [ -d "$HOME/.agents" ] || [ -d "$PROJECT/.agents" ]; then
      install_to "$(project_dir agents)"; found=1
    fi
    if [ "$found" -eq 0 ]; then
      echo "Which AI tool is this project for? No known tool folder found."
      echo "Run again with --tool claude | codex | gemini | agents (e.g. ./install.sh --project \"$PROJECT\" --tool claude)."
      exit 1
    fi
  fi
elif [ -n "$TOOL" ]; then
  install_to "$(home_dir "$TOOL")"
else
  found=0
  [ -d "$HOME/.claude" ]             && { install_to "$(home_dir claude)"; found=1; }
  [ -d "$HOME/.codex" ]              && { install_to "$(home_dir codex)"; found=1; }
  [ -d "$HOME/.agents" ]             && { install_to "$(home_dir agents)"; found=1; }
  [ -d "$HOME/.gemini/antigravity" ] && { install_to "$(home_dir antigravity)"; found=1; }
  [ -d "$HOME/.gemini" ] && [ -f "$HOME/.gemini/settings.json" ] && { install_to "$(home_dir gemini)"; found=1; }
  if [ "$found" -eq 0 ]; then
    echo "No known AI tool folder found. Use --tool, --dir or --agents-md (see --help)."; exit 1
  fi
fi

remember_local() { # note a project-only install, but only in a ~/.handoff that already exists
  list="$HOME/.handoff/local-installs.txt"
  [ -d "$HOME/.handoff" ] || return 0
  grep -qxF "$PROJECT" "$list" 2>/dev/null && return 0
  [ "$DRY" -eq 1 ] || echo "$PROJECT" >> "$list"
  echo "→ remembered in $list, so --update and --uninstall find this project by themselves"
}

update_local() { # --update with no target also refreshes the remembered project-only installs
  list="$HOME/.handoff/local-installs.txt"
  [ -f "$list" ] || return 0
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    for sub in .claude/skills .agents/skills .gemini/skills; do
      [ -f "$p/$sub/mph-resume/$MARK" ] && install_to "$p/$sub"
    done
  done < "$list"
}

if [ -n "$PROJECT" ]; then
  remember_local
  echo
  [ "$DRY" -eq 1 ] && echo "(dry run: nothing was changed)"
  echo "$installed installed, $skipped skipped."
  echo "Nothing was written outside $PROJECT (no shared files in ~/.handoff, no settings changed)."
  echo "Without ~/.handoff: no general working-style profile (project profiles only); the safety guard and the"
  echo "long-conversation note need a normal install (./install.sh) and are not set up."
  echo "Later: ./install.sh --project \"$PROJECT\" --update  ·  ./install.sh --uninstall --project \"$PROJECT\""
  echo "Next: open the project with your AI tool and run /mph-setup-project."
  exit 0
fi

[ "$UPDATE" -eq 1 ] && update_local
place_rules
echo
[ "$DRY" -eq 1 ] && echo "(dry run: nothing was changed)"
echo "$installed installed, $skipped skipped."
echo "Next: open a project with your AI tool and run /mph-setup-project (or just say \"set up this project\")."

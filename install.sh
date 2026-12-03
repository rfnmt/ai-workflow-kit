#!/usr/bin/env bash
# Install or update the AI task workflow kit in a repository.
#   ./install.sh [target-dir] [--update] [--no-global]
# Safe on existing projects: files you own are never overwritten.
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/payload"
TARGET="."; UPDATE=0; GLOBAL=1
for arg in "$@"; do
  case "$arg" in
    --update) UPDATE=1 ;;
    --no-global) GLOBAL=0 ;;
    -h|--help) sed -n '2,4p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "unknown option: $arg" >&2; exit 2 ;;
    *) TARGET="$arg" ;;
  esac
done
[ -d "$TARGET" ] || { echo "not a directory: $TARGET" >&2; exit 1; }
command -v python3 >/dev/null || { echo "python3 is required" >&2; exit 1; }
TARGET="$(cd "$TARGET" && pwd)"
cd "$TARGET"

say() { printf '  %-9s %s\n' "$1" "$2"; }

# Files the kit owns: installed fresh, replaced only with --update.
kit_file() {
  local rel="$1"
  mkdir -p "$(dirname "$rel")"
  if [ ! -e "$rel" ]; then cp "$KIT/$rel" "$rel"; say added "$rel"
  elif cmp -s "$KIT/$rel" "$rel"; then :
  elif [ "$UPDATE" = 1 ]; then cp "$KIT/$rel" "$rel"; say updated "$rel"
  else say kept "$rel (differs from kit; use --update to replace)"
  fi
}
# Files you own: created once, never touched again.
own_file() {
  local rel="$1"
  mkdir -p "$(dirname "$rel")"
  if [ ! -e "$rel" ]; then cp "$KIT/$rel" "$rel"; say added "$rel"; fi
}

echo "Installing into $TARGET"
for f in .ai/WORKFLOW.md .ai/bin/aiw .ai/templates/task.md \
         .ai/prompts/onboard.md .ai/prompts/spec.md .ai/prompts/run.md .ai/prompts/review.md \
         .claude/agents/task-reviewer.md \
         .claude/skills/task-onboard/SKILL.md .claude/skills/task-spec/SKILL.md \
         .claude/skills/task-run/SKILL.md .claude/skills/task-review/SKILL.md; do
  kit_file "$f"
done
for f in .ai/RISK.md .ai/verify.sh .ai/agent-cmd .ai/.gitignore .ai/tasks/.gitkeep; do
  own_file "$f"
done
chmod +x .ai/bin/aiw .ai/verify.sh

# Instruction files. AGENTS.md is the shared one; CLAUDE.md imports it.
HAD_AGENTS=0; [ -e AGENTS.md ] && HAD_AGENTS=1
HAD_CLAUDE=0; [ -e CLAUDE.md ] && HAD_CLAUDE=1
if [ "$HAD_AGENTS" = 0 ]; then
  if [ "$HAD_CLAUDE" = 1 ]; then
    printf '# Project guide for AI agents\n\nProject context lives in CLAUDE.md.\n\n' > AGENTS.md
  else
    cp "$KIT/AGENTS.md" AGENTS.md
  fi
  say added AGENTS.md
fi
if grep -q 'ai-workflow:start' AGENTS.md; then
  if [ "$UPDATE" = 1 ]; then
    python3 - "$KIT/workflow-block.md" <<'PY'
import re, sys
block = open(sys.argv[1]).read().strip()
text = open("AGENTS.md").read()
new = re.sub(r"<!-- ai-workflow:start -->.*?<!-- ai-workflow:end -->", lambda m: block, text, flags=re.S)
if new != text:
    open("AGENTS.md", "w").write(new)
    print("  updated   AGENTS.md (workflow section)")
PY
  fi
else
  { if [ -s AGENTS.md ] && [ -n "$(tail -c1 AGENTS.md)" ]; then echo; fi; echo; cat "$KIT/workflow-block.md"; } >> AGENTS.md
  say edited "AGENTS.md (appended the workflow section)"
fi
if [ "$HAD_CLAUDE" = 0 ]; then
  cp "$KIT/CLAUDE.md" CLAUDE.md; say added CLAUDE.md
elif ! grep -q '^@AGENTS\.md' CLAUDE.md; then
  { if [ -n "$(tail -c1 CLAUDE.md)" ]; then echo; fi; printf '\n@AGENTS.md\n'; } >> CLAUDE.md
  say edited "CLAUDE.md (appended the @AGENTS.md import)"
fi

python3 .ai/bin/aiw register >/dev/null && say listed "on your cross-project board"
if [ "$GLOBAL" = 1 ] && [ -d "$HOME/.local/bin" ]; then
  cp "$KIT/.ai/bin/aiw" "$HOME/.local/bin/aiw"; chmod +x "$HOME/.local/bin/aiw"
  say installed "$HOME/.local/bin/aiw (so you can type 'aiw' anywhere)"
elif [ "$GLOBAL" = 1 ]; then
  echo "  tip       put 'aiw' on your PATH:  mkdir -p ~/.local/bin && cp .ai/bin/aiw ~/.local/bin/"
fi

git rev-parse --git-dir >/dev/null 2>&1 || echo "  note      this is not a git repository yet; run 'git init' and make a first commit"
cat <<'MSG'

Next:
  1. Onboard the project (once). In your coding agent, run:
       /task-onboard            (Claude Code)
       "Follow .ai/prompts/onboard.md"   (any other agent)
  2. Review what it filled in, then commit:
       git add .ai .claude AGENTS.md CLAUDE.md && git commit -m "Add AI task workflow"
MSG

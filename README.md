# AI task workflow kit

A small set of files you install into any repository so that AI agents can
take a task from a one-line request to a verified, reviewed result, and you
are involved only three times: to approve the spec, to answer a question if
one comes up, and to read a 25-line handoff at the end.

Works with Claude Code, Cursor, and any agent that reads `AGENTS.md`; the
prompts also work pasted into a chat app or used as system prompts in your
own scripts. Needs git and Python 3.8+. No other dependencies.

## Install

```bash
./install.sh /path/to/repo        # new or existing project
./install.sh /path/to/repo --update   # later, to pick up a newer kit
```

On an existing project nothing of yours is overwritten: the installer adds
its files, appends one short section to `AGENTS.md`, and adds an
`@AGENTS.md` import to `CLAUDE.md` if it is missing. It also puts `aiw` in
`~/.local/bin` (skip with `--no-global`) and lists the repo on your board.

Then, once per project:

1. Run the onboarding prompt in your coding agent: `/task-onboard` in Claude
   Code, or "Follow .ai/prompts/onboard.md" anywhere else. It fills in
   `AGENTS.md` (commands, map, conventions), writes `.ai/verify.sh` (the
   project's checks) and lists the high-risk paths in `.ai/RISK.md`.
2. Read what it wrote. This is the one review that pays for all later ones.
3. Commit: `git add .ai .claude AGENTS.md CLAUDE.md && git commit -m "Add AI task workflow"`

## The loop

| Step | You | The agent |
|---|---|---|
| 1. Request | `/task-spec add rate limiting to login` | Reads the code, writes the spec, sets it to *needs me* |
| 2. Approve (about a minute) | `aiw show 4`, then `aiw approve 4` | |
| 3. Work | `aiw run 4` (background) or `/task-run 4` | Implement on the current branch (`aiw run`: in its own worktree), run checks until they pass, independent review, write the handoff. Changes are left uncommitted for you |
| 4. Decide | `aiw show 4`, then `aiw done 4` and merge, or `aiw reply 4 -m "..."` | Picks the task up again with your note |

Between steps 2 and 4 you are free. If the agent hits one of the
stop-and-ask rules, the task appears under NEEDS ME with the question;
answer in the task file or with `aiw reply 4 -m "use the existing Redis client"`.

Two or three times a day, instead of reacting to each completion:

```
$ aiw board
NEEDS ME (3)
  api  T-004  high    review (high)        2h   Add rate limiting to login
  web  T-012  medium  question: which db?  40m  Persist draft comments
  web  T-013  low     approve spec         10m  Fix navbar overflow
RUNNING (2)
  ...
```

How deep you review follows the risk tier (`.ai/RISK.md`): for low, read the
handoff; for medium, also open the places listed under "Look at"; for high,
read the diff.

## Commands

| Command | What it does |
|---|---|
| `aiw board` | Every registered project, NEEDS ME first. `--json` for scripts |
| `aiw list` | This project only. `-a` includes done and dropped |
| `aiw new "title"` | Create a task file by hand (the spec prompt does this for you) |
| `aiw show <id>` | The part of the task you need now: the spec, the questions, or the handoff with the diff size |
| `aiw approve <id> [-m note]` | Approve the spec; the task becomes *ready* |
| `aiw reply <id> -m note` | Answer a question or send review feedback; the task becomes *ready* again |
| `aiw run <id>` | Create the worktree and launch your agent in the background |
| `aiw start <id> [--here]` | Only create the branch and worktree (`--here`: branch in the current checkout) |
| `aiw done <id>` / `aiw drop <id>` | Accept or abandon. Only you run these |
| `aiw verify` | Run `.ai/verify.sh` |

Ids can be typed as `T-004` or `4`. Use `aiw -p <project> ...` to act on
another registered project without changing directory.

## Hands-off runs

`aiw run` launches whatever one-line command is in `.ai/agent-cmd`, inside
the task's worktree, with output going to `.ai/worktrees/<id>.log`. Examples
are in that file. If the agent exits without handing off, the task moves to
NEEDS ME with "agent stopped without handoff" so nothing stalls silently.

A headless agent cannot ask for permission, so allow it to edit files and to
run your check commands (for Claude Code: a permission mode plus allow rules
in `.claude/settings.json`). Start with one low-risk task and read the log.

## What is where

```
AGENTS.md              project context, loaded by every agent (yours to edit)
CLAUDE.md              imports AGENTS.md for Claude Code
.ai/WORKFLOW.md        the rules agents follow: lifecycle, stop-and-ask, handoff format
.ai/RISK.md            risk tiers and this project's high-risk paths (yours)
.ai/verify.sh          this project's checks (yours)
.ai/agent-cmd          the command `aiw run` launches (yours)
.ai/prompts/           onboard, spec, run, review: the same text for every tool
.ai/templates/task.md  the task file layout
.ai/tasks/             one file per task: spec, questions, log, handoff
.ai/bin/aiw            the CLI
.claude/skills/        /task-onboard, /task-spec, /task-run, /task-review
.claude/agents/        task-reviewer, the fresh-context reviewer
```

## Using it from each tool

- **Claude Code**: the four slash commands above. `/task-run` hands the
  review step to the `task-reviewer` subagent.
- **Cursor and other agents that read AGENTS.md**: say "Follow
  .ai/prompts/spec.md for: <request>" and "Follow .ai/prompts/run.md for
  task T-004". For the review step, open a new chat with
  `.ai/prompts/review.md`.
- **Chat apps**: paste `.ai/prompts/spec.md`, `.ai/templates/task.md` and
  your request to draft a spec away from the repo; save the result into
  `.ai/tasks/`.
- **Your own pipelines**: use the prompt files as system prompts, `aiw
  board --json` to read state and `aiw set` to write it.

## Keeping it working

- When you correct an agent on the same thing twice, add one line under
  Lessons in `AGENTS.md`. That file is the only place context needs to live.
- When a bad change gets through, add the check that would have caught it to
  `.ai/verify.sh`, or the path to `.ai/RISK.md`.
- The board warns when more than five tasks are in flight (`AIW_WIP` changes
  the number). More parallel work than you can review only moves the queue.
- Task files travel with their branch and merge with the code, so the spec
  and handoff end up in your history next to the change.

## Notes

- Worktrees live in `.ai/worktrees/` (git-ignored). Set `AIW_WORKTREE_DIR`
  to put them elsewhere if a tool of yours scans that folder.
- `aiw done` and `aiw drop` commit the one-line status change to the task
  file. Set `AIW_AUTOCOMMIT=0` to stop that.
- The CLI is written for macOS and Linux. On Windows use WSL.

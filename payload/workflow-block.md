<!-- ai-workflow:start -->
## Task workflow

Work in this repo runs through task files in `.ai/tasks/`.

- Before starting any task, read `.ai/WORKFLOW.md` and the task file. The spec is the contract.
- To write a spec from a one-line request, follow `.ai/prompts/spec.md`.
- To work a task, follow `.ai/prompts/run.md`.
- Before handing off: `.ai/bin/aiw verify` must pass and the Handoff section must be filled in.
- Stop and ask instead of guessing when `.ai/WORKFLOW.md` says to. Risk tiers are in `.ai/RISK.md`.
- Never stage, commit, push or create/switch branches unless told to; leave changes uncommitted in the current branch.
- Do not write summary or design documents unless the spec asks for them.

## Chat replies

Your final reply in chat is for a busy human. Keep it brief:

- Only what they must know (outcome, problems, anything not verified) and any decision they must make, with your recommendation.
- A few short bullets or lines. No recap of steps taken, no file lists, no restating the diff, no closing offers.
- If nothing needs their attention, say so in one line. They will ask follow-up questions if they want more.
- This applies only to chat. Task files, docs and code comments stay as complete and detailed as their own instructions require.
<!-- ai-workflow:end -->

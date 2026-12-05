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
<!-- ai-workflow:end -->

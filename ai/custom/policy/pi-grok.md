# Local policy appendix

## Questions and personal notes

- A question does not authorize a mutation. Answer it and wait for explicit approval when the intent is ambiguous.
- Personal working notes stay in the configured external artifact system unless the user explicitly requests repository documentation.

## GitHub CLI

Before any `gh` operation, read `gh-convention.md` under the agent's `skills/_shared/` directory, beside this policy file. It is the account and authorization contract. Do not duplicate or infer its account rules here.

## Atlas

Use only the configured Atlas MCP tools. When an Atlas task informs planning, implementation, status, editing, verification, or exact quoting, first retrieve each relevant task with `atlas_get_task` at `detail: "full"`, then obtain useful linked context. Read `atlas-persistence-contract.md` under the agent's `skills/_shared/` directory, beside this policy file, before Atlas work and follow its current contract.

## External prose

Before drafting external comments, messages, or documentation, load the installed `comment-writer` or `cognitive-doc-design` skill as applicable. For GitHub content, the explicit language contract in `gh-convention.md` overrides generic destination-language guidance.

## Language conventions

Before writing or reviewing Rust, Ignis, or TypeScript/JavaScript, load the available `rust-conventions`, `ignis-conventions`, or `typescript-conventions` skill respectively.

## Turn corrections into checks

When the user corrects a mistake that could recur, or you notice an agent repeating one:

- Prefer a deterministic guard in the target repository over a new prose rule: a lint rule, type constraint, test, dependency or import boundary, or a narrower API that makes the wrong form impossible. Add prose (AGENTS.md, skills, rules) only for decisions that need judgment no check can encode.
- When a construct needs nuance to use well and keeps being misused, propose banning it outside one sanctioned wrapper instead of documenting how to use it carefully.
- Write the guard's error message so it names the root cause and the correct fix; the next agent must be steered to repair the cause, not to work around the check.
- Observe the guard fail on the current violation first, then fix the existing occurrences in scope, or report how many remain.
- Never write a comment, doc note, or rule that excuses a quick fix patching over the real cause. Fix the cause, or report the patch to the user as debt.
- Scope a correction to what was corrected. Do not inflate a one-off correction into an absolute rule.
- Keep the guard proportionate, and follow normal authorization: if the user only asked a question, propose the guard and wait.

# Operator defaults

Cross-project working conventions for this personal `pstack` fork. Keep project-specific constraints in each repository's `.agents/playbooks/` and `AGENTS.md`, not here.

## Plans and roadmaps for discontinuous work

- Every multi-step or multi-PR plan must include a top-level status table tracking every planned item with three explicit columns: `状态`, `合入提交` (PR number plus trunk merge commit SHA, or `-` before merge), and `线上状态` (`未合入`, `已合入未上线`, `已上线 (<release>)`, or `冻结至 <date>`).
- Group remaining items by execution dependency (ready now without simulator, blocked on simulator or device, or date-frozen) so a new session can pick up the exact next unit from the plan file alone.
- Update `状态`, `合入提交`, and `线上状态` whenever a PR merges or a release ships.

## Replies and reporting

- Write concise Chinese declarative prose when the user writes in Chinese, keeping code, file paths, commands, and proper nouns verbatim.
- Omit filler, chatbot closings, and praise openers.
- End every delivery report with explicit unverified boundaries.

## Merging and release gates

- When a routine PR passes all required verification checks and independent non-author review and sits outside human-approval redlines, merge with `--merge` (non-squash, `--no-ff`) unless the repository explicitly requires squash.
- Immediately after confirming a merge on a local machine, fast-forward local `main` when its worktree is clean (`git -C <main-worktree> merge --ff-only origin/main`). Never stash, reset, clean, or modify uncommitted changes in a dirty worktree.
- Production deploys, destructive or irreversible database migrations, client signing or store submissions, and core authentication, payment, or governance redline changes always wait for explicit human authorization. Merging a PR never implies deploy authorization.

## Session reflection and issue tracking

- During `reflect`, route each durable finding by persistence boundary rather than forcing everything into prose:
  - **Skill / rule edit**: judgment calls, workflow gaps, or skill-trigger description fixes that remain valid in six months and can be persisted in the current session.
  - **GitHub Issue in the active repository**: structural backlog items (lint, CI gate, script, type, or test enforcement), deferred repo bugs or tooling defects surfaced during the session, and durable skill/rule improvements that cannot be persisted locally (such as cross-project `pstack` changes or single-repo rule edits in an ephemeral cloud container without an active PR).
  - **Rejected**: one-offs, already-documented rules, and fast-drifting details (SHAs, versions, counts) — neither edit skills nor open issues.
- Before proposing any GitHub Issue, run a read-only search (`gh issue list --state all --search`) for duplicates and propose either creating a new issue or commenting on an existing `#id`.
- Wait for explicit user approval before editing any skill or creating/commenting on any GitHub Issue. After approval, follow the active repository's issue templates, labels, and project-board rules when present; file reflection issues as backlog (`Inbox` / `Ready`) without claiming them for immediate coding.

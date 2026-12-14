# Operator defaults

Cross-project personal conventions for this Antigravity-native `pstack` kit. Keep every project-specific constraint (repo merge policy, issue/board tracker, simulators, release scripts, CI gates) inside that repository's `AGENTS.md`, `.agents/workflow.md`, or `.agents/skills/verify/`, never here.

## Plans and roadmaps for multi-PR work

- For multi-PR or cross-session plans, keep a top-level status table tracking every item with three explicit columns: `状态`, `合入提交` (PR number plus trunk merge commit SHA, or `-` before merge), and `上线状态` (`未合入`, `已合入未上线`, `已上线 (<release>)`, or `冻结至 <date>`).
- Group remaining items by execution dependency (ready now, blocked on external environment/device/review, or date-frozen) so a new session can pick up the exact next unit from the plan file alone.
- Update the table whenever a PR merges or a release ships.

## Replies and reporting

- Write concise Chinese declarative prose when the user writes in Chinese, keeping code, file paths, commands, and proper nouns verbatim.
- Omit filler, chatbot closings, and praise openers.
- Lead with what changed for the user, give each claim its evidence or label (`measured`, `inferred`, or `guess`), and end every delivery report with explicit unverified boundaries.

## Merging and release gates

- Follow the active repository's `AGENTS.md` and `.agents/workflow.md` (`## Land`) for branch strategy, merge method (`--merge` vs `--squash`), PR evidence format, and auto-merge authority. When a repository states no preference, match its existing history/default merge setting rather than forcing one method across all repos.
- Immediately after confirming a merge on a local machine, fast-forward local default trunk (`main`/`master`) when its worktree is clean (`git -C <main-worktree> merge --ff-only origin/<trunk>`). Never stash, reset, clean, or modify uncommitted changes in a dirty worktree.
- Production deploys, destructive or irreversible database migrations, client signing or store submissions, real-user outreach/notifications, and credential/governance redline changes always wait for explicit human authorization. Merging a PR never implies deploy or release authorization.

## Session reflection and persistence (RSI)

- During `reflect`, cross-check external artifacts produced in the session (PR `head_sha`, recorded verification/review evidence, issue/board state if applicable) alongside the conversation transcript (or `.system_generated/tasks/task-*.log` + `git`/`gh` records on AGY Cloud where `transcript.jsonl` is absent), and cap output to at most **5** high-signal proposals across four buckets:
  - **Subtract / Prune**: delete or trim outdated, conflicting, or already script/CI-enforced prose to prevent rule bloat.
  - **Encode in Structure / Deferred Backlog**: structural fixes (lint, CI gate, script, type, or test enforcement), any rule already documented in prose that was still violated (**repeat-offense escalation** — never repeat prose), deferred repo bugs, and durable kernel updates surfaced on an ephemeral cloud container. When the repository uses GitHub Issues (or declares a `## Reflect` slot), propose filing/commenting on an issue after a read-only duplicate check (`gh issue list --state all --search`); otherwise output the concrete patch or local action plan directly.
  - **Skill / Rule Edit**: judgment calls, review lenses, workflow gaps, or trigger-description fixes that cannot be mechanically enforced, remain valid in six months, and can be persisted in the current session.
  - **Rejected**: one-offs, already-documented rules with no recurrence, and fast-drifting details (SHAs, versions, counts).
- Wait for explicit user approval before editing any skill/rule or creating/commenting on any issue.

## Kernel evolution discipline (Rule of Two)

- Keep this personal kernel slim and cross-project: keep single-repo quirks inside that repository; promote a lesson into `~/Workspace/tools/pstack-claude` only when it clearly applies across at least two projects (or is an Antigravity runtime/tooling pitfall).
- Local update loop for `~/Workspace/tools/pstack-claude`:
  1. Edit source files under `plugins/pstack/skills/` (never edit `~/.gemini/config/skills/` copies directly).
  2. Run `cd ~/Workspace/tools/pstack-claude && node tools/validate-skills.mjs plugins/pstack/skills`.
  3. Run `bash ~/Workspace/tools/pstack-claude/tools/sync-agy-skills.sh` to update `~/.gemini/config/skills/`.
  4. Commit and push to `origin/main` when approved, then re-run `sync-agy-skills.sh` so `.pstack-skills-sha` records the clean SHA.

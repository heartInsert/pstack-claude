# Antigravity runtime notes for pstack

This kit runs natively on Antigravity (`agy` local and AGY Cloud remote devboxes). Keep these runtime rules and per-skill nuances in mind.

## Core Antigravity execution rules

- **Built-in subagents only (quota protection)**: Antigravity bills custom/plugin subagent types at 4x quota. Always use built-in `TypeName: "self"` (needs file writes, shell commands, network, or MCP) or `TypeName: "research"` (network-free read-only sandbox for code review and exploration). Never pass custom agent names such as `poteto-agent`, `comment-sicko`, `thermo-nuclear-review-subagent`, or `pstack:*`.
- **Model tiers (`invoke_subagent`)**: Valid values are `inherit` (default — omit `Model`), `flash_lite`, `flash`, and `pro`. Default to omitting `Model` so subagents inherit the active session model unless the user or role explicitly calls for a lighter/heavier tier.
- **No slow interactive `--watch` on remote devboxes**: Avoid commands like `gh pr checks <pr> --watch --interval 5` that print `Press Ctrl+C to quit.` with >=5s silent gaps; they repeatedly trigger AGY's idle-prompt detection. Use `gh run watch <run_id> --compact --exit-status`, a project helper script, or quiet non-interactive polling.
- **Transcript & Cloud fallback**: Check `<appDataDir>/brain/<conversation-id>/.system_generated/logs/transcript.jsonl` first (`<appDataDir>` is `~/.gemini/antigravity`, `~/.gemini/antigravity-cli`, or `~/.gemini/antigravity-ide`). On remote devboxes (such as `jetski_remote_agents_3p_devbox`) where `logs/transcript.jsonl` is absent, do not search unrelated directories: state the transcript coverage gap upfront and fall back to `<appDataDir>/brain/<conversation-id>/.system_generated/tasks/task-*.log`, active context/compaction summaries, and `git log` / `gh` records.
- **Worktree isolation for concurrent writers**: Use `Workspace: "share"` on `invoke_subagent` (or an explicit `git worktree add` path named in `Prompt`) whenever parallel subagents write files. For large fan-out or staged pipelines, prefer `run_workflow`.
- **Skill authoring & 24 KB limit**: Keep each `SKILL.md` concise and under 24 KB (`agy-customizations` progressive disclosure). Project skills live under `.agents/skills/<name>/SKILL.md`.
- **Task tracking**: Use `update_steps` (<=12 short imperative titles) for live user visibility and keep an uncommitted `todo.md` (`.audit/<task-slug>.todo.md` when sessions share a checkout) whenever a playbook needs verbatim step checklists with `skip: <reason>` lines.

## Per-skill Antigravity nuances

| Skill | Antigravity execution note |
|-------|----------------------------|
| `thermos` | Spawn two parallel `invoke_subagent` calls with `TypeName: "research"`, pointing each at `../thermo-nuclear-review/SKILL.md` and `../thermo-nuclear-code-quality-review/SKILL.md`. Explicitly tell `research` reviewers **never** to run build, test, or network commands (such as `go test`, compiler builds, or package fetches) inside the network-free read-only sandbox; keep all builds and tests in the parent session or dedicated verification runner. When a reviewer needs `gh` or shell access, use `TypeName: "self"` and forbid file writes. |
| `no-comments` | Dispatch via `invoke_subagent` with `TypeName: "self"` and tell it to read `../poteto-mode/references/agents/comment-sicko.md` in full first. |
| `arena` / `interrogate` | Spawn parallel `invoke_subagent` calls omitting `Model` (`inherit`) unless the user requests specific tiers. Because `invoke_subagent` cannot pick distinct model families, do not fake diversity by mixing `pro`/`flash`/`flash_lite`; note explicitly that cross-family model diversity was not established (and skip `arena` Phase C cross-family judge). |
| `architect` | For large or contested designs, run `arena` via parallel `invoke_subagent` calls. |
| `swarm` | Each worker is an `invoke_subagent` call; use `Workspace: "share"` or `git worktree add` for file-writing workers. Consider `run_workflow` for deterministic fan-out + aggregation. |
| `how` / `why` / `teach` | `how` uses a `research` subagent; `why` inspects git history and active MCP tools exposed to the session; `teach` runs `how` + `why` in parallel and uses `image-generator` when visuals help. |
| `recall` / `reflect` | Use Antigravity transcript paths and the Cloud remote devbox fallback above. Never read `~/.claude/projects/`. |
| `create-verification-skill` / `maintain-verification-skill` | Generate and maintain project verification skills under `.agents/skills/verify/SKILL.md`. |
| `create-formal-verification-skill` / `maintain-formal-verification-skill` | Write project formal verification skills under `.agents/skills/<area>/SKILL.md`. |
| `babysit` | Use `schedule` (with `DurationSeconds` or `CronExpression`) for self-paced wakeups and `ask_question` when human input is needed. |
| `automate-me` | Follow `agy-customizations` alongside `unslop`; route cross-project defaults to `poteto-mode/references/operator-defaults.md` and single-repo rules to that repository's `AGENTS.md` or `.agents/workflow.md`. |
| `figure-it-out` / `typescript-best-practices` | Read referenced engineering principles from `../poteto-mode/references/principles.md`. |

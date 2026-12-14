---
name: pstack-thermos
description: "【双重深度审查】并行跑“Bug/安全”与“代码质量”两位独立审查员。"
---

# Thermos (Antigravity Native)

Run two independent read-only review passes in parallel via Antigravity's built-in `research` subagents, then synthesize their findings on the exact verified `head_sha`.

## Workflow

1. Determine the review scope (PR, branch diff against trunk, or changed files) and capture the exact `head_sha`.
2. Gather the scoped diff and key file excerpts so reviewers can audit without guessing.
3. Launch two parallel `invoke_subagent` calls in the same turn, both with `TypeName: "research"` and `Model` omitted (`inherit`, unless the user explicitly asks for a tier):
   - **Reviewer 1 (Bug / Security)**: tell it in `Prompt` to read `../thermo-nuclear-review/SKILL.md` (pass expanded absolute path) in full first, then audit bugs, breakages, security, devex regressions, test/gate anti-gaming, scope drift, and contract mismatches.
   - **Reviewer 2 (Code Quality)**: tell it in `Prompt` to read `../thermo-nuclear-code-quality-review/SKILL.md` (pass expanded absolute path) in full first, then audit maintainability, structure, file-size growth, spaghetti branching, abstractions, and codebase health.
   - **Sandbox guardrail**: Explicitly tell both `research` reviewers **never** to run build, test, compiler, or network commands (e.g. `go test`, `gradle`, `xcodebuild`, package fetches) inside the network-free read-only sandbox. Keep all build/test execution in the parent session or dedicated verification runner. If a reviewer needs `gh` or shell access to inspect PR comments, use `TypeName: "self"` and explicitly forbid file writes.
4. End the turn and wait for both subagents to report back (never poll in a loop).
5. Synthesize findings with highest-severity issues first, deduplicated across both reviewers. Weight overlapping findings more heavily, resolve disagreements with evidence, and state a clear `PASS` or `FAIL` verdict tied to `head_sha`.

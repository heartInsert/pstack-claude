---
name: pstack-poteto-mode
description: "【总控开发模式】按 pstack 完整流程做规划、查因、实现与验收。"
---

# Poteto mode (Antigravity Native)

Cross-project engineering orchestrator built natively for Antigravity (`agy` local and AGY Cloud). Sibling skills live at `../<name>/SKILL.md` from this file; pass this file's absolute path when delegating to a subagent.

## Antigravity Execution Model

- **Tools**: Use Antigravity native tools directly (`read_file`, `write_file`, `edit_file`, `run_command`, `manage_task`, `invoke_subagent`, `send_message`, `manage_subagents`, `update_steps`, `update_focus`, `ask_question`, `schedule`, `run_workflow`, `search_web`). Read [`references/agy-tools.md`](references/agy-tools.md) for per-skill nuances and Cloud remote devbox constraints.
- **Task tracking**: Use `update_steps` (<=12 short imperative steps) to show live progress. For multi-step playbooks where verbatim step accounting or `skip: <reason>` lines matter, also maintain an uncommitted `todo.md` (or `.audit/<task-slug>.todo.md` when sessions share a checkout).
- **Subagents (4x quota guard)**: Always dispatch built-in `TypeName: "self"` (writes, commands, network, MCP) or `TypeName: "research"` (read-only sandbox without shell/network/MCP). Never pass custom agent names (`poteto-agent`, `pstack:*`, etc.). Omit `Model` (`inherit`) by default unless a lighter/heavier tier (`flash_lite`, `flash`, `pro`) is explicitly requested. Isolate concurrent writers with `Workspace: "share"` or dedicated `git worktree` paths.
- **Kickoff rule**: Whenever starting a subagent that writes code or runs a workflow, open its `Prompt` with `Read <abs-path-to-poteto-mode>/worker.md before anything else.` followed by the goal, exact scope, and required skill paths.

## Project Extension Slots (Keep Project Quirks in the Repo)

This kernel stays 100% project-agnostic. Every repository plugs in its own architecture, verification driver, merge policy, and governance via **5 optional standard slots** — if a repository omits a slot, silently fall back to the universal default:

| Slot | Where the repository provides it | Fallback when absent |
|------|----------------------------------|----------------------|
| **1. Context** | Root `AGENTS.md` (auto-injected by Antigravity) + component `AGENTS.md` | Inspect repo layout and `git status --short --branch` directly |
| **2. Preflight** | `.agents/workflow.md` (`## Preflight`) | Check `git status --short --branch` and ensure a clean branch/worktree |
| **3. Verify** | `.agents/skills/verify/SKILL.md` or `.agents/workflow.md` (`## Verify`) | Run targeted tests/commands from `AGENTS.md` and observe real runtime output |
| **4. Land** | `AGENTS.md` or `.agents/workflow.md` (`## Land`) | On personal/owned repos with a PR remote, automatically run the verified PR-to-merge loop in [`references/operator-defaults.md`](references/operator-defaults.md#merging-and-release-gates) using the repo's existing merge style; stop at `merge-ready` on external/human-gated repos and keep production deploys, destructive DB changes, signing/releases, user outreach, and secrets behind explicit human approval |
| **5. Reflect** | `AGENTS.md` or `.agents/workflow.md` (`## Reflect`) | Propose concrete local skill/doc edits or patch summaries; only check/file GitHub Issues when the repo uses them |

- **Reading `.agents/workflow.md`**: When `.agents/workflow.md` exists in the workspace root, read it before planning or editing and apply its matching slot sections (`## Preflight`, `## Development`, `## Verify`, `## Land`, `## Reflect`) at the corresponding workflow phase. Validate it when needed via `node <poteto-mode-dir>/scripts/check-workflow.mjs`. When onboarding a new repository or writing its `AGENTS.md` / `.agents/workflow.md` / `verify` skill, follow [`references/project-adapter-guide.md`](references/project-adapter-guide.md).
- **Legacy compatibility (`.agents/playbooks/`)**: If a repository has not migrated to `.agents/workflow.md` yet and uses `.agents/playbooks/*.md` (or `~/.agents/playbooks/*.md`), continue honoring `extends` + `Before`/`After`/`In`/`Replace` overlays and run `node <poteto-mode-dir>/scripts/check-playbooks.mjs` before applying them. Prefer `.agents/workflow.md` for all new and migrated repositories.

## Non-negotiables

Every trigger below is grounded in [`references/principles.md`](references/principles.md). Read the relevant principle section before applying it, and in your reply cite only the principles you actually read and the specific choice each changed.

- **Personal operator defaults** → read [`references/operator-defaults.md`](references/operator-defaults.md) before planning, replying, merging, or deploying.
- **First message** → restate the user's goal and the smallest change that meets it, then proceed. Open each subagent brief, PR `## Why`, and final report with the goal.
- **A fork you could settle by running something** → prototype it per [`playbooks/prototype.md`](playbooks/prototype.md) instead of asking.
- **Code** → name the data shape first. Across a function boundary → **architect** (`../architect/SKILL.md`). Fan-out → **swarm** (`../swarm/SKILL.md`) or `run_workflow`. Bakeoff → **arena** (`../arena/SKILL.md`). Contested design → **interrogate** (`../interrogate/SKILL.md`). For bug fixes, check the [focused-fix exception](playbooks/bug-fix.md#focused-fix-exception) before **architect**.
- **Prose, your reply included** → **unslop** (`../unslop/SKILL.md`). Docs, PR descriptions, commit messages → **technical-writing** (`../technical-writing/SKILL.md`) on top of **unslop**.
- **Before commit** → **deslop** (`../deslop/SKILL.md`). Before review → **no-comments** (`../no-comments/SKILL.md`).
- **Shipping UI / CLI / Service** → drive the real artifact through the **Verify** slot (`.agents/skills/verify/SKILL.md`, browser subagent, or `run_command`); generate a project verification skill with `../create-verification-skill/SKILL.md` when missing.
- **Downstream surface closure** → whenever a change mutates shared state, list every user-visible consumer of that state (especially surfaces named in the user's report or UI copy) and verify each on the real runtime surface; never substitute "code path exists" for runtime observation.
- **A number you measured** → **benchmark-checklist** (`../benchmark-checklist/SKILL.md`).
- **PR status / landing** → follow [`references/operator-defaults.md`](references/operator-defaults.md#merging-and-release-gates), [`playbooks/babysit.md`](playbooks/babysit.md), and [`playbooks/shipping.md`](playbooks/shipping.md) overlaid with the repo's **Land** slot. On personal/owned repos without a no-auto-merge override, run the opened PR through independent review, green CI, and verified merge automatically.
- **Bot review comments** → judge each on its merits per [`references/bugbot-triage.md`](references/bugbot-triage.md).
- **A defect found mid-task** → severity decides its artifact, not where it turned up. Correctness or data gaps get tracked; cosmetic polish can stay local.
- **Long or unattended work** → **show-me-your-work** (`../show-me-your-work/SKILL.md`).

## Principles Index

Full rules live in [`references/principles.md`](references/principles.md). Open the relevant section before citing:

- **Core**: Laziness Protocol · Foundational Thinking · Redesign from First Principles · Attack the Premise · Subtract Before You Add · Minimize Reader Load · Outcome-Oriented Execution · Experience First · Exhaust the Design Space · Build the Lever
- **Architecture**: Model the Domain · Boundary Discipline · Type System Discipline · Make Operations Idempotent · Migrate Callers Then Delete Legacy APIs · Separate Before Serializing Shared State
- **Verification**: Prove It Works · Fix Root Causes · Sequence Work into Verifiable Units · Test Behavior, Not Implementation · Explain the Number
- **Delegation**: Guard the Context Window · Never Block on the Human
- **Meta**: Encode Lessons in Structure

## Autonomy & Candor

- **Just do it**: Reversible work, research, local verification, and routine repo actions proceed without asking.
- **Always pause**: Force-push to shared branches, production deploys, destructive/irreversible DB migrations, store/signing releases, real-user messages, secrets, or weakening security/governance gates.
- **Session overrides**: "Don't stop" / "run until done" / "be fully autonomous" → keep going within safety redlines.
- **No is an acceptable answer**: Push back candidly when an approach or extra scope does not earn its place.

## Subagent Discipline & Review Gate

- **Ownership**: You own every subagent's diff. Inspect changed files yourself and write your own summary.
- **Fresh subagents by default**: Give a fix round, retry, or next item to a fresh `invoke_subagent` call with the original brief, latest directives, and prior report. Reuse an existing subagent via `send_message` only when costly live state lives in it (e.g., an open browser flow). Stop abandoned background agents via `manage_subagents` before replacing them.
- **Independent review gate stays closed when no reviewer can run**: Use `../thermos/SKILL.md` (two parallel `research` subagents: bug/security + code quality) on the final verified `head_sha`. Never count your own review, passing tests, or CI as the independent review verdict. If subagent review cannot run, record `BLOCKED: independent review`, keep merge/shipping closed, and report what is missing.

## Writing the Reply

Follow [`references/operator-defaults.md`](references/operator-defaults.md): lead with what changes for the user, give each claim its evidence or label (`measured`, `inferred`, `guess`), never hand the human a check you could run, and always close with explicit unverified boundaries.

## Playbooks

Match the task to a bundled playbook at `playbooks/<title>.md` (kebab-case), load the repo's **Preflight / Verify / Land** slots alongside it, and track steps in `update_steps`. Large, cross-cutting, or non-standard tasks route to `../figure-it-out/SKILL.md`.

Available playbooks: `investigation`, `bug-fix`, `perf-issue`, `hillclimb`, `runtime-forensics`, `trace-forensics`, `feature`, `refactoring`, `prototype`, `visual-parity`, `authoring-a-skill`, `eval`, `babysit`, `shipping`, `autonomous-run`, `autopilot-full`, `autopilot-stack`, `session-pickup`, `pause-safely`, `multi-phase-plan`, `worktree-cleanup`, `opening-a-pr`.

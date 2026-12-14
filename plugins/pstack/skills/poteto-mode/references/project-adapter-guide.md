# Project Adapter Guide (Onboarding a New Repository to `pstack`)

Use this guide whenever initializing or auditing a repository's Antigravity + `pstack` configuration. All project-specific details stay inside the target repository; never put single-repo quirks into the global `pstack` kernel.

## 1. Choose the Right Adoption Level

Pick the smallest level that fits the repository:

| Level | When to use | Files inside the target repo |
|-------|-------------|------------------------------|
| **Level 0 (Zero Config)** | Throwaway repos, quick scripts, external OSS contributions | None — run `/pstack-poteto-mode` directly using repo conventions |
| **Level 1 (Standard — 80% of repos)** | Typical Web, backend, CLI, mobile, or library repositories | Root `AGENTS.md` + optional `.agents/skills/verify/SKILL.md` |
| **Level 2 (Governed Monorepo)** | Multi-surface repos with mandatory preflight locks, custom runners, PR evidence gates, or board automation | Level 1 + `.agents/workflow.md` (5-slot adapter) + domain skills under `.agents/skills/` |

## 2. Rule Placement Boundary (Golden Split)

- **Global kernel (`~/Workspace/tools/pstack-claude`)**: Cross-project engineering discipline and Antigravity runtime rules that hold across `>=2` repositories (**Rule of Two**).
- **Repo root `AGENTS.md`** *(auto-injected by Antigravity)*: Static facts — architecture/directory map, build/test commands, Git branch & merge policy (`--merge` vs `--squash`), and human-approval redlines.
- **Repo `.agents/skills/verify/SKILL.md`**: Executable verification playbook proving changes on the real artifact (CLI, HTTP server, browser, simulator, test suite).
- **Repo `.agents/workflow.md`**: Only for operational hooks that must run at specific lifecycle phases (`Preflight`, `Development`, `Verify`, `Land`, `Reflect`). Do **not** duplicate static facts already written in `AGENTS.md`.

## 3. Standard 5-Slot Contract (`.agents/workflow.md`)

`poteto-mode` checks for `.agents/workflow.md` in the workspace root. Use any subset of these five level-2 headings (omitted slots fall back silently to universal defaults):

- `## Preflight`: Pre-edit gates (baseline sync, issue creation, lock claiming, worktree rules).
- `## Development`: Contract-first rules, schema/migration order, domain invariants.
- `## Verify`: Custom runner/scheduler dispatch, simulator/UI gates, teardown requirements.
- `## Land`: Conflict preflight, PR evidence checks, CI wait helper, merge method, board convergence.
- `## Reflect`: Post-session issue tracker / backlog routing conventions.

Validate `.agents/workflow.md` from any repository root with:

```bash
node "$HOME/.gemini/config/skills/poteto-mode/scripts/check-workflow.mjs" "$PWD"
```

Requirements enforced by `check-workflow.mjs`: regular file (not symlink), non-empty, `<= 24,000` bytes, and at least one recognized standard `##` slot heading (`Context`, `Preflight`, `Development`, `Verify`, `Land`, `Reflect`).

## 4. Minimal Templates

### Template A: `AGENTS.md` (Level 1 — Recommended Default)

```markdown
# AGENTS.md

<One-sentence summary of the repository and tech stack.>

## Hard Rules
- **Git & Merge**: Default branch is `main`. Branch from `origin/main`. Merge PRs with `<--squash | --merge>`. Never force-push `main` or overwrite others' uncommitted edits.
- **Security**: Never commit secrets, `.env` credentials, keys, or real user data.
- **Human Approval Required**: Production deploys, destructive/irreversible DB migrations, store/package releases, real-user notifications, and security/gate weakening always wait for explicit user approval.

## Architecture & Commands
- Core layout: `<src/ | services/ | apps/>`
- Build / lint / test:
  - `<lint command>`
  - `<unit test command>`
  - `<integration / e2e command>`

## Verification & Delivery
- Verify changes against the real runtime or automated tests before reporting done.
- Report exact commands run, results, and any unverified boundaries.
```

### Template B: `.agents/skills/verify/SKILL.md` (Optional Verification Driver)

```markdown
---
name: verify
description: "Run real-artifact verification for <project-name> and clean up temporary state."
---

# Verify <project-name>

1. Run targeted unit and lint checks: `<command>`.
2. Start or exercise the real artifact (`<server / CLI / UI command>`) and verify the changed user-observable behavior.
3. Capture command outputs (or screenshots for UI changes) as evidence.
4. Tear down temporary servers, test databases, or scratch artifacts before finishing.
```

### Template C: `.agents/workflow.md` (Level 2 — Only When Lifecycle Hooks Are Needed)

```markdown
# <Project> Repository Workflow (5-Slot Adapter)

Project-specific lifecycle hooks for `pstack`. Static architecture, commands, and redlines live in `AGENTS.md`.

## Preflight
- <Optional: issue / lock / worktree preflight command>

## Development
- <Optional: contract-first or domain-specific implementation rule>

## Verify
- <Optional: dedicated test runner, simulator, or screenshot gate>

## Land
- <Optional: PR evidence check, CI wait script, merge method, or board closeout>

## Reflect
- <Optional: issue template / labels / backlog routing for pstack-reflect>
```

## 5. Cloud Remote Agents Onboarding

- **Cross-project default**: Upload the personal thin launchers generated by `bash ~/Workspace/tools/pstack-claude/tools/build-agy-cloud-skills.sh` to Antigravity **Customizations > Skills**. Any cloud repository automatically gets `pstack` and reads its own `AGENTS.md`, `.agents/workflow.md`, and `.agents/skills/verify/`.
- **Optional repo-pinned SHA**: Only Level 2 repositories that need CI to pin an exact `pstack` commit SHA should add `.agents/environment.json` + a bootstrap script pinning `PSTACK_REF=<40-char-sha>` and running `check-workflow.mjs` in CI.

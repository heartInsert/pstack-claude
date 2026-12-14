---
name: pstack-automate-me
description: "【沉淀个人风格】把你的工作偏好整理成跨项目默认或项目规则。"
---

# Automate me (Antigravity Native)

Turn recurring user working conventions into durable rules placed at the exact right boundary (personal kernel vs single repository), following `agy-customizations` and `../unslop/SKILL.md`.

## Placement Boundary (Rule of Two)

Classify every preference before writing:

- **Cross-project working conventions** (reply style, planning tables, safety gates, delegation habits that hold across >=2 projects): update [`../poteto-mode/references/operator-defaults.md`](../poteto-mode/references/operator-defaults.md) inside `~/Workspace/tools/pstack-claude` instead of creating a duplicate `-mode` skill or editing `~/.gemini/config/skills/` directly.
- **Cross-project standalone repeatable workflows**: create `plugins/pstack/skills/<task-name>/SKILL.md` in `~/Workspace/tools/pstack-claude` (keep under 24 KB).
- **Single-repository rules** (repo merge method, issue/board tracker, freezes, release scripts, platform constraints): write them to that repository's `AGENTS.md` or `.agents/workflow.md`, never into the personal kernel.

After editing `~/Workspace/tools/pstack-claude`, run the 4-step sync loop:
1. Validate: `cd ~/Workspace/tools/pstack-claude && node tools/validate-skills.mjs plugins/pstack/skills`
2. Sync local Antigravity skills: `bash ~/Workspace/tools/pstack-claude/tools/sync-agy-skills.sh`
3. Verify the active repository workflow (when `.agents/workflow.md` or `.agents/playbooks/` exists): `node ~/.gemini/config/skills/poteto-mode/scripts/check-workflow.mjs`
4. Commit and push to `origin/main` when approved, then re-run step 2 so `.pstack-skills-sha` records the clean SHA. Regenerate AGY Cloud thin launchers via `bash ~/Workspace/tools/pstack-claude/tools/build-agy-cloud-skills.sh` only when adding or changing uploaded `/` commands.

## Flow

1. **Check existing conventions**: Read `../poteto-mode/references/operator-defaults.md` and the current repository's `AGENTS.md` / `.agents/workflow.md` first so you update in place rather than duplicating.
2. **Mine recent history**: Inspect recent Antigravity transcripts under `<appDataDir>/brain/` (bounded to the current workspace/conversations, falling back to `git log`, PRs, and active context on remote devboxes) for recurring corrections:
   - Response style (length, language, structure, tone)
   - Delegation and verification habits
   - Review, git, and release preferences
   - Anti-patterns the user repeatedly rejects
3. **Clarify & classify**: Present the candidate preferences grouped by **Cross-project kernel** vs **This repository only**, ask `ask_question` for any ambiguous trade-offs, and prune anything already covered or easily enforced by lint/CI.
4. **Draft, unslop, and verify**: Write concise declarative prose (`../unslop/SKILL.md`), apply only after user approval, and complete the sync/validation loop above.

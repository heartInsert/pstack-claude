### Opening a PR

Invoked at the end of every other playbook.

Work from a git worktree off trunk, and keep unrelated work out of it. Rebase into small, landable commits. Run `/deslop` over the diff before commit. Before you commit, merge, or deploy from a worktree, list the live agents and stop every one that holds it, including grandchildren you never launched. Confirm each stop, then run `git status` and read the tree you are about to ship.

Title: `type(scope): subject`, naming a real symbol when one carries the change. Check the repository's `AGENTS.md` and `.agents/workflow.md` (`## Land`) first for mandatory PR metadata (issue link or exemption tag, final `head_sha`, independent review verdict, `## Unverified Boundaries`, governance/contract declarations, and preflight validation script) and honor them verbatim. Otherwise, keep the body to a one-minute briefing under 40 lines with these `##` headings in order, dropping empty ones: `## Why`, `## What changed`, `## Scope`, `## Tradeoffs` (only rejected alternatives a reviewer would otherwise ask about), `## Blast Radius`, `## Verification`, `## Unverified Boundaries`.

Stack follow-ups by base branch. Open PRs ready (`draft: false`, or `gh pr create` without `--draft`, or `origin pr create --status open` when Origin's CLI resolves the repository) unless the repository's `## Land` gate requires opening as `--draft` while verification or independent review is still running. Opening a PR does not start a babysit.

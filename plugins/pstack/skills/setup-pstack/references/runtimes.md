# Antigravity Runtime Configuration

This personal `pstack` kit runs natively on Antigravity (`agy` local and AGY Cloud).

## Model tiers

Antigravity's `invoke_subagent` accepts only four `Model` tier values:
- `inherit` (default — omit `Model` to use the parent session's active model)
- `flash_lite` (fastest/lightest tier for trivial mechanical tasks)
- `flash` (lighter/faster tier for simple tasks)
- `pro` (larger tier for complex work)

## Subagent policy

- Use only built-in `TypeName: "self"` and `TypeName: "research"` (custom/plugin subagents incur 4x quota cost).
- Default to omitting `Model` (`inherit`) unless the user explicitly configures or requests a specific tier.
- See [`../../poteto-mode/references/agy-tools.md`](../../poteto-mode/references/agy-tools.md) for per-skill execution nuances.

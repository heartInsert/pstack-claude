#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source_skills_root="$repo_root/plugins/pstack/skills"
out_dir="$repo_root/dist/agy-cloud-skills"
skills_csv="poteto-mode,reflect,ketchup,thermos"
repo_url="${PSTACK_REPO_URL:-https://github.com/heartInsert/pstack-claude.git}"
default_ref="${PSTACK_REF:-main}"

usage() {
  cat <<'EOF'
Usage: bash tools/build-agy-cloud-skills.sh [options]

Generates lightweight Antigravity Remote Agents Personal Skill upload folders
(each containing only SKILL.md + scripts/bootstrap-pstack.sh) that appear in
cloud `/` menus across all projects and bootstrap the full pstack skill tree
into $HOME/.gemini/config/skills on first use.

Options:
  --out <dir>        Output directory (default: <repo>/dist/agy-cloud-skills)
  --skills <csv>     Comma-separated source skill folder names
                     (default: poteto-mode,reflect,ketchup,thermos)
  --repo-url <url>   Personal pstack fork URL
                     (default: https://github.com/heartInsert/pstack-claude.git)
  --ref <ref>        Default git ref when no repo setup script is present
                     (default: main)
  -h, --help         Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --out)
      [[ $# -ge 2 ]] || { echo "Missing value for --out" >&2; exit 2; }
      out_dir="$2"
      shift 2
      ;;
    --skills)
      [[ $# -ge 2 ]] || { echo "Missing value for --skills" >&2; exit 2; }
      skills_csv="$2"
      shift 2
      ;;
    --repo-url)
      [[ $# -ge 2 ]] || { echo "Missing value for --repo-url" >&2; exit 2; }
      repo_url="$2"
      shift 2
      ;;
    --ref)
      [[ $# -ge 2 ]] || { echo "Missing value for --ref" >&2; exit 2; }
      default_ref="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

normalize_dir_path() {
  local p="$1"
  while [[ "$p" == */ && "$p" != "/" ]]; do
    p="${p%/}"
  done
  printf '%s' "$p"
}

out_dir="$(normalize_dir_path "$out_dir")"
if [[ -z "$out_dir" || "$out_dir" == "/" || "$out_dir" == "." || "$out_dir" == ".." ]]; then
  echo "Refusing unsafe out_dir: '$out_dir'" >&2
  exit 2
fi
if [[ -L "$out_dir" ]]; then
  echo "Refusing symlinked out_dir: '$out_dir'" >&2
  exit 2
fi

for cmd in python3 mkdir rm chmod; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Missing required command: $cmd" >&2; exit 1; }
done

mkdir -p "$out_dir"

write_bootstrap_script() {
  local target_script="$1"
  cat >"$target_script" <<EOF
#!/usr/bin/env bash
set -euo pipefail

raw_skills_dir="\${AGY_SKILLS_DIR:-\$HOME/.gemini/config/skills}"
repo_url="\${PSTACK_REPO_URL:-$repo_url}"
pstack_ref="\${PSTACK_REF:-$default_ref}"
force_sync="\${PSTACK_FORCE_SYNC:-0}"
ignore_repo_setup="\${PSTACK_IGNORE_REPO_SETUP:-0}"

normalize_dir_path() {
  local p="\$1"
  while [[ "\$p" == */ && "\$p" != "/" ]]; do
    p="\${p%/}"
  done
  printf '%s' "\$p"
}

skills_dir="\$(normalize_dir_path "\$raw_skills_dir")"
if [[ -z "\$skills_dir" || "\$skills_dir" == "/" || "\$skills_dir" == "." || "\$skills_dir" == ".." ]]; then
  echo "Refusing unsafe skills_dir: '\$raw_skills_dir'" >&2
  exit 2
fi
if [[ -L "\$skills_dir" ]]; then
  echo "Refusing symlinked skills_dir: '\$skills_dir'" >&2
  exit 2
fi

if [[ "\$force_sync" != "1" ]] \\
  && [[ -f "\$skills_dir/poteto-mode/SKILL.md" ]] \\
  && [[ -f "\$skills_dir/poteto-mode/references/operator-defaults.md" ]]; then
  echo "pstack ready at \$skills_dir"
  exit 0
fi

# Prefer the active repository's pinned cloud setup script when present so
# repo-specific playbook anchors and commit pins are honored.
if [[ "\$ignore_repo_setup" != "1" ]]; then
  repo_root=""
  if command -v git >/dev/null 2>&1 && git rev-parse --show-toplevel >/dev/null 2>&1; then
    repo_root="\$(git rev-parse --show-toplevel)"
  elif [[ -f "./scripts/cloud/setup_agy_pstack.sh" ]]; then
    repo_root="\$(pwd)"
  fi
  if [[ -n "\$repo_root" && -f "\$repo_root/scripts/cloud/setup_agy_pstack.sh" ]]; then
    PSTACK_SKILLS_DIR="\$skills_dir" \\
      PSTACK_FORCE="\$force_sync" \\
      QUITTR_CLOUD_PSTACK_SKILLS_DIR="\$skills_dir" \\
      QUITTR_PSTACK_FORCE="\$force_sync" \\
      bash "\$repo_root/scripts/cloud/setup_agy_pstack.sh"
    if [[ -f "\$skills_dir/poteto-mode/SKILL.md" ]]; then
      exit 0
    fi
  fi
fi

for cmd in git mktemp rm bash; do
  command -v "\$cmd" >/dev/null 2>&1 || { echo "Missing required command: \$cmd" >&2; exit 1; }
done

mkdir -p "\$skills_dir"
stage="\$(mktemp -d "\${skills_dir}/.pstack-bootstrap.XXXXXX")"
trap 'rm -rf "\$stage"' EXIT

git init -q "\$stage/repo"
git -C "\$stage/repo" remote add origin "\$repo_url"
git -C "\$stage/repo" -c protocol.version=2 fetch --depth 1 --quiet origin "\$pstack_ref"
git -C "\$stage/repo" checkout --quiet FETCH_HEAD

if [[ -f "\$stage/repo/tools/sync-agy-skills.sh" ]]; then
  bash "\$stage/repo/tools/sync-agy-skills.sh" --target "\$skills_dir"
else
  echo "Missing tools/sync-agy-skills.sh in \$repo_url@\$pstack_ref" >&2
  exit 1
fi

if [[ ! -f "\$skills_dir/poteto-mode/SKILL.md" ]]; then
  echo "Bootstrap finished but \$skills_dir/poteto-mode/SKILL.md is missing" >&2
  exit 1
fi
EOF
  chmod 0755 "$target_script"
}

IFS=',' read -r -a skill_dirs <<<"$skills_csv"
built_count=0

for raw_dir in "${skill_dirs[@]}"; do
  skill_dir="$(printf '%s' "$raw_dir" | tr -d '[:space:]')"
  [[ -n "$skill_dir" ]] || continue

  src_md="$source_skills_root/$skill_dir/SKILL.md"
  if [[ ! -f "$src_md" ]]; then
    echo "Source skill not found: $src_md" >&2
    exit 1
  fi

  meta="$(python3 - "$src_md" <<'PY'
import re
import sys

text = open(sys.argv[1], encoding="utf-8").read()
m = re.match(r"^---[ \t]*\n(.*?)\n---[ \t]*(?:\n|$)", text, re.S)
if not m:
    raise SystemExit(f"Missing frontmatter in {sys.argv[1]}")
front = m.group(1)
name_m = re.search(r"^name:[ \t]*(.+)$", front, re.M)
desc_m = re.search(r"^description:[ \t]*(.+)$", front, re.M)
if not name_m or not desc_m:
    raise SystemExit(f"Missing name/description in {sys.argv[1]}")
name = name_m.group(1).strip().strip('"').strip("'")
desc_line = desc_m.group(1).strip()
print(name)
print(desc_line)
PY
)"
  front_name="$(printf '%s\n' "$meta" | sed -n '1p')"
  desc_raw="$(printf '%s\n' "$meta" | sed -n '2p')"

  if [[ ! "$front_name" =~ ^[a-z0-9][a-z0-9_-]*$ ]]; then
    echo "Unsafe frontmatter name '$front_name' in $src_md" >&2
    exit 2
  fi

  bundle_dir="$out_dir/$front_name"
  rm -rf "$bundle_dir"
  mkdir -p "$bundle_dir/scripts"

  write_bootstrap_script "$bundle_dir/scripts/bootstrap-pstack.sh"

  if [[ "$skill_dir" == "poteto-mode" ]]; then
    cat >"$bundle_dir/SKILL.md" <<EOF
---
name: $front_name
description: $desc_raw
---

# $front_name (Cloud Launcher)

Thin cross-project cloud launcher for the full personal \`pstack\` suite (\`$repo_url\`).

1. Run [bootstrap-pstack.sh](./scripts/bootstrap-pstack.sh) (located beside this file) to ensure the full \`pstack\` skill tree is present at \`\$HOME/.gemini/config/skills/\`.
2. Read these three files in full before acting:
   - \`\$HOME/.gemini/config/skills/poteto-mode/SKILL.md\`
   - \`\$HOME/.gemini/config/skills/poteto-mode/references/agy-tools.md\`
   - \`\$HOME/.gemini/config/skills/poteto-mode/references/operator-defaults.md\`
3. Apply the active repository's extension slots: read \`AGENTS.md\` and \`.agents/workflow.md\` (when present, validated via \`node "\$HOME/.gemini/config/skills/poteto-mode/scripts/check-workflow.mjs"\`), plus \`.agents/skills/verify/\` when present. Legacy \`.agents/playbooks/\` is also supported automatically by \`check-workflow.mjs\`.
4. Follow the full \`poteto-mode\` instructions verbatim for the user's request, routing to sibling skills under \`\$HOME/.gemini/config/skills/<name>/SKILL.md\`. Do not re-enter this launcher.
EOF
  else
    cat >"$bundle_dir/SKILL.md" <<EOF
---
name: $front_name
description: $desc_raw
---

# $front_name (Cloud Launcher)

Thin cross-project cloud launcher for \`$skill_dir\` from the personal \`pstack\` suite (\`$repo_url\`).

1. Run [bootstrap-pstack.sh](./scripts/bootstrap-pstack.sh) (located beside this file) to ensure the full \`pstack\` skill tree is present at \`\$HOME/.gemini/config/skills/\`.
2. Read these three files in full before acting:
   - \`\$HOME/.gemini/config/skills/$skill_dir/SKILL.md\`
   - \`\$HOME/.gemini/config/skills/poteto-mode/references/agy-tools.md\`
   - \`\$HOME/.gemini/config/skills/poteto-mode/references/operator-defaults.md\`
3. Execute the full \`$skill_dir\` skill verbatim for the user's request, resolving any sibling references under \`\$HOME/.gemini/config/skills/\`. Do not re-enter this launcher.
EOF
  fi

  built_count=$((built_count + 1))
done

echo "Generated $built_count cloud upload skill folders under $out_dir"
ls -la "$out_dir"

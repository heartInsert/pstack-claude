#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source_skills_root="$repo_root/plugins/pstack/skills"
raw_target_dir="${AGY_SKILLS_DIR:-$HOME/.gemini/config/skills}"
dry_run=0

usage() {
  cat <<'EOF'
Usage: bash tools/sync-agy-skills.sh [--dry-run] [--target <skills-dir>]

Syncs plugins/pstack/skills/* from this repository into Antigravity's global
skills directory (default: $HOME/.gemini/config/skills) as an independent local
copy, preserving any unrelated user-created skills in the target directory.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      dry_run=1
      shift
      ;;
    --target)
      [[ $# -ge 2 ]] || { echo "Missing value for --target" >&2; exit 2; }
      raw_target_dir="$2"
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

target_dir="$(normalize_dir_path "$raw_target_dir")"
if [[ -z "$target_dir" || "$target_dir" == "/" || "$target_dir" == "." || "$target_dir" == ".." ]]; then
  echo "Refusing unsafe target_dir: '${raw_target_dir}'" >&2
  exit 2
fi
if [[ -L "$target_dir" ]]; then
  echo "Refusing symlinked target_dir: '${target_dir}'" >&2
  exit 2
fi
if [[ ! -d "$source_skills_root" ]]; then
  echo "Missing source skills directory: $source_skills_root" >&2
  exit 1
fi

for cmd in cp rm mv mktemp find sort grep; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Missing required command: $cmd" >&2; exit 1; }
done

manifest_file="$target_dir/.pstack-skills-manifest"
sha_file="$target_dir/.pstack-skills-sha"

if [[ "$dry_run" == "1" ]]; then
  count=0
  for skill_md in "$source_skills_root"/*/SKILL.md; do
    [[ -e "$skill_md" || -L "$skill_md" ]] || continue
    skill_src_dir="$(dirname "$skill_md")"
    skill_name="$(basename "$skill_src_dir")"
    if [[ ! "$skill_name" =~ ^[a-z0-9][a-z0-9_-]*$ ]]; then
      echo "[dry-run] skip unsafe name: $skill_name" >&2
      continue
    fi
    if [[ -L "$skill_src_dir" || -L "$skill_md" || ! -f "$skill_md" ]]; then
      echo "Refusing symlinked source skill or SKILL.md: $skill_src_dir" >&2
      exit 2
    fi
    if [[ -n "$(find "$skill_src_dir" -type l -print -quit)" ]]; then
      echo "Refusing source skill containing internal symlinks: $skill_src_dir" >&2
      exit 2
    fi
    if [[ -L "$target_dir/$skill_name" ]]; then
      echo "Refusing symlinked target skill directory: $target_dir/$skill_name" >&2
      exit 2
    fi
    count=$((count + 1))
  done
  echo "[dry-run] Would sync $count skills from $source_skills_root -> $target_dir"
  exit 0
fi

mkdir -p "$target_dir"
stage="$(mktemp -d "${target_dir}/.pstack-sync-stage.XXXXXX")"
trap 'rm -rf "$stage"' EXIT

new_manifest="$stage/new-manifest.txt"
: >"$new_manifest"

# Phase 1: Validate all source & target paths and stage clean copies before mutating $target_dir.
staged_count=0
for skill_md in "$source_skills_root"/*/SKILL.md; do
  [[ -e "$skill_md" || -L "$skill_md" ]] || continue
  skill_src_dir="$(dirname "$skill_md")"
  skill_name="$(basename "$skill_src_dir")"
  if [[ ! "$skill_name" =~ ^[a-z0-9][a-z0-9_-]*$ ]]; then
    echo "Skipping skill directory with unsafe name: $skill_name" >&2
    continue
  fi
  if [[ -L "$skill_src_dir" || -L "$skill_md" || ! -f "$skill_md" ]]; then
    echo "Refusing symlinked source skill or SKILL.md: $skill_src_dir" >&2
    exit 2
  fi
  if [[ -n "$(find "$skill_src_dir" -type l -print -quit)" ]]; then
    echo "Refusing source skill containing internal symlinks: $skill_src_dir" >&2
    exit 2
  fi
  dest_dir="$target_dir/$skill_name"
  if [[ -L "$dest_dir" ]]; then
    echo "Refusing symlinked target skill directory: $dest_dir" >&2
    exit 2
  fi
  cp -R "$skill_src_dir" "$stage/skill-$skill_name"
  printf '%s\n' "$skill_name" >>"$new_manifest"
  staged_count=$((staged_count + 1))
done

if [[ "$staged_count" -eq 0 ]]; then
  echo "No SKILL.md directories found under $source_skills_root" >&2
  exit 1
fi

# Phase 2: Move validated skill folders into $target_dir.
while IFS= read -r skill_name || [[ -n "$skill_name" ]]; do
  [[ -n "$skill_name" ]] || continue
  dest_dir="$target_dir/$skill_name"
  if [[ -d "$dest_dir" ]]; then
    rm -rf "$dest_dir"
  fi
  mv "$stage/skill-$skill_name" "$dest_dir"
done <"$new_manifest"

# Phase 3: Remove previously synced pstack skills absent from the repo,
# while preserving any unrelated user-created skills in $target_dir.
if [[ -f "$manifest_file" ]]; then
  while IFS= read -r old_name || [[ -n "$old_name" ]]; do
    [[ "$old_name" =~ ^[a-z0-9][a-z0-9_-]*$ ]] || continue
    if ! grep -Fxq "$old_name" "$new_manifest"; then
      old_target="$target_dir/$old_name"
      if [[ ! -L "$old_target" && -d "$old_target" ]]; then
        rm -rf "$old_target"
      fi
    fi
  done <"$manifest_file"
fi

LC_ALL=C sort -u "$new_manifest" >"$manifest_file"

if command -v git >/dev/null 2>&1 && git -C "$repo_root" rev-parse HEAD >/dev/null 2>&1; then
  head_sha="$(git -C "$repo_root" rev-parse HEAD)"
  if [[ -n "$(git -C "$repo_root" status --porcelain -- plugins/pstack/skills)" ]]; then
    head_sha="${head_sha}-dirty"
  fi
  printf '%s\n' "$head_sha" >"$sha_file"
fi

echo "Synced $staged_count skills from $source_skills_root -> $target_dir"

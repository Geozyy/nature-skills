#!/usr/bin/env bash
# Expose the checked-out Nature Skills to Codex without duplicating source.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
src="$root/skills"
dst="$root/.agents/skills"
check=0
case "${1:-}" in
  "") ;;
  --check) check=1 ;;
  *) echo "Usage: bash scripts/setup-codex-cloud.sh [--check]" >&2; exit 2 ;;
esac
if (( $# > 1 )); then echo "Too many arguments" >&2; exit 2; fi
[[ -d "$src" && -f "$src/nature-shared/SKILL.md" ]] || { echo "Missing source skills or nature-shared" >&2; exit 1; }
# Never write through a symlinked destination parent or overwrite user files.
[[ ! -L "$root/.agents" && ! -L "$dst" ]] || { echo "Unexpected symlinked destination" >&2; exit 1; }
if (( ! check )); then mkdir -p "$dst"; fi
[[ -d "$dst" ]] || { echo "Missing $dst; run setup first" >&2; exit 1; }
shopt -s nullglob
count=0
bad=0
for skill in "$src"/*; do
  [[ -d "$skill" && -f "$skill/SKILL.md" ]] || continue
  name="${skill##*/}"
  link="$dst/$name"
  target="../../skills/$name"
  if [[ -L "$link" && "$(readlink "$link")" == "$target" && -f "$link/SKILL.md" ]]; then
    :
  elif [[ -e "$link" || -L "$link" ]]; then
    echo "Conflict (not overwritten): $link" >&2; bad=1; continue
  elif (( check )); then
    echo "Missing link: $link" >&2; bad=1; continue
  else
    ln -s "$target" "$link"
  fi
  printf 'OK %s\n' "$name"
  count=$((count + 1))
done
# Remove only stale links created in the exact managed relative-link format.
for link in "$dst"/*; do
  [[ -L "$link" ]] || continue
  name="${link##*/}"
  [[ "$(readlink "$link")" == "../../skills/$name" ]] || continue
  [[ -f "$src/$name/SKILL.md" ]] && continue
  if (( check )); then
    echo "Stale link: $link" >&2; bad=1
  else
    rm -- "$link"
    echo "Removed stale managed link: $name"
  fi
done
printf 'Validated %s skill directories (including shared support).\n' "$count"
(( count > 0 && bad == 0 ))

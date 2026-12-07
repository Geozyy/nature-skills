#!/usr/bin/env bash
# Expose Nature Skills and the pinned ARS-Codex suite without duplicating source.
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
printf 'Validated %s Nature skill directories (including shared support).\n' "$count"
(( count > 0 && bad == 0 ))

# ARS-Codex: install only the pinned gitlink, never a moving branch.
ars_rel="vendor/academic-research-skills-codex"
ars="$root/$ars_rel"
ars_name="academic-research-suite"
ars_src="$ars/skills/$ars_name"
ars_link="$dst/$ars_name"
ars_target="../../$ars_rel/skills/$ars_name"
[[ ! -L "$root/vendor" && ! -L "$ars" ]] || { echo "Unexpected symlinked ARS source" >&2; exit 1; }
pin="$(git -C "$root" ls-files --stage -- "$ars_rel" | awk '$1 == "160000" && $3 == "0" {print $2}')"
[[ "$pin" =~ ^[0-9a-f]{40}$ ]] || { echo "Missing pinned ARS gitlink" >&2; exit 1; }
if [[ -e "$ars_link" || -L "$ars_link" ]]; then
  [[ -L "$ars_link" && "$(readlink "$ars_link")" == "$ars_target" ]] || { echo "ARS link conflict (not overwritten): $ars_link" >&2; exit 1; }
elif (( check )); then
  echo "Missing ARS link: $ars_link" >&2; exit 1
fi
if [[ ! -f "$ars_src/SKILL.md" ]]; then
  if (( check )); then
    echo "ARS not initialized; run setup with GitHub access" >&2; exit 1
  fi
  git -C "$root" submodule update --init --checkout -- "$ars_rel"
fi
[[ -e "$ars/.git" ]] || { echo "ARS submodule checkout missing" >&2; exit 1; }
actual="$(git -C "$ars" rev-parse HEAD)"
if [[ "$actual" != "$pin" ]]; then
  if (( check )); then
    echo "ARS checkout mismatch: expected $pin, got $actual" >&2; exit 1
  fi
  [[ -z "$(git -C "$ars" status --porcelain)" ]] || { echo "ARS checkout has local changes; refusing to switch" >&2; exit 1; }
  git -C "$root" submodule update --init --checkout -- "$ars_rel"
fi
[[ "$(git -C "$ars" rev-parse HEAD)" == "$pin" ]] || { echo "ARS pin verification failed" >&2; exit 1; }
[[ -z "$(git -C "$ars" status --porcelain)" ]] || { echo "ARS checkout has local changes" >&2; exit 1; }
for f in SKILL.md manifest.json ars/shared codex; do
  [[ -e "$ars_src/$f" ]] || { echo "Missing ARS resource: $f" >&2; exit 1; }
done
grep -Eq '^name:[[:space:]]+academic-research-suite[[:space:]]*
 "$ars_src/SKILL.md" || { echo "Unexpected ARS skill name" >&2; exit 1; }
if [[ ! -L "$ars_link" ]]; then ln -s "$ars_target" "$ars_link"; fi
[[ -f "$ars_link/SKILL.md" ]] || { echo "Broken ARS link" >&2; exit 1; }
printf 'OK %s (%s)\n' "$ars_name" "$(cat "$ars/VERSION")"
printf 'Validated %s combined skill directories (including nature-shared).\n' "$((count + 1))"


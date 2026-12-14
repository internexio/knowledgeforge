#!/usr/bin/env bash
# publish-variants.sh: compile the Claude Code and Claude Projects builds from this repo
# and push them to their standalone repos (knowledgeforge-cc, knowledgeforge-cp).
#
# Replaces the old GitHub Actions compile PRs, which needed a stored cross-repo token.
# This uses your local git credentials instead, so there is no secret to manage.
#
# Usage (from anywhere):
#   scripts/publish-variants.sh --dry-run   # compile and show what would change, push nothing
#   scripts/publish-variants.sh             # compile, commit, push to origin main
#
# Run it after any change under modules/, platform-bindings/, or hooks/kf_module_index.txt
# has been merged to this repo's main.
set -euo pipefail

CORE="$(cd "$(dirname "$0")/.." && pwd)"
CC="${KF_CC_REPO:-$CORE/../knowledgeforge-cc}"
CP="${KF_CP_REPO:-$CORE/../knowledgeforge-cp}"
DRY=0; [ "${1:-}" = "--dry-run" ] && DRY=1

[ "$(git -C "$CORE" rev-parse --show-toplevel)" = "$CORE" ] || { echo "core is not a git toplevel: $CORE"; exit 2; }
[ -z "$(git -C "$CORE" status --porcelain --untracked-files=no)" ] || { echo "core has uncommitted changes; commit first"; exit 2; }
SHA="$(git -C "$CORE" rev-parse --short HEAD)"
VER="$(sed -n 's/^version: *//p' "$CORE/kf.yaml" | head -1)"
# The compiler needs PyYAML; the default python3 in non-interactive shells often lacks it.
PY=""; for c in python3.11 python3.12 python3 python3.13; do command -v "$c" >/dev/null && "$c" -c 'import yaml' 2>/dev/null && { PY="$c"; break; }; done
[ -n "$PY" ] || { echo "no python with PyYAML found (pip install pyyaml)"; exit 2; }

publish() {  # publish <label> <repo-dir> <expected-origin-substring> <compile-target> <pathspec>...
  local label="$1" repo="$2" want="$3" target="$4"; shift 4
  local paths=("$@")  # only these paths are ever staged (never local files like .beads or settings.local.json)
  [ -d "$repo/.git" ] || { echo "[$label] not found: $repo"; return 2; }
  repo="$(cd "$repo" && pwd)"
  [ "$(git -C "$repo" rev-parse --show-toplevel)" = "$repo" ] || { echo "[$label] bad toplevel"; return 2; }
  git -C "$repo" remote get-url origin | grep -q "$want" || { echo "[$label] origin is not $want"; return 2; }
  [ "$(git -C "$repo" branch --show-current)" = "main" ] || { echo "[$label] not on main"; return 2; }
  [ -z "$(git -C "$repo" status --porcelain --untracked-files=no)" ] || { echo "[$label] uncommitted changes"; return 2; }
  git -C "$repo" fetch -q origin
  git -C "$repo" merge-base --is-ancestor origin/main HEAD || { echo "[$label] origin/main has commits you lack; pull first"; return 2; }

  "$PY" "$CORE/compiler/kf-compile.py" --target "$target" --output "$repo" >/dev/null
  if [ "$label" = "CC" ]; then
    mkdir -p "$repo/.claude/hooks" && cp "$CORE/hooks/kf_module_index.txt" "$repo/.claude/hooks/"
  fi
  if [ -z "$(git -C "$repo" status --porcelain -- "${paths[@]}")" ]; then echo "[$label] up to date"; return 0; fi
  git -C "$repo" status --short -- "${paths[@]}" | sed "s/^/[$label] /" | head -20
  if [ "$DRY" = 1 ]; then git -C "$repo" checkout -q -- "${paths[@]}"; echo "[$label] dry run: nothing committed, changes reverted"; return 0; fi
  git -C "$repo" add -- "${paths[@]}"
  git -C "$repo" commit -q -m "chore(compile): $label build from knowledgeforge@$SHA (KF $VER)"
  git -C "$repo" push -q origin main
  echo "[$label] pushed: $(git -C "$repo" rev-parse --short HEAD)"
}

publish CC "$CC" internexio/knowledgeforge-cc.git claude-code ".claude" ":!.claude/settings.local.json"
publish CP "$CP" internexio/knowledgeforge-cp.git claude-projects "[0-9][0-9]_*.md"

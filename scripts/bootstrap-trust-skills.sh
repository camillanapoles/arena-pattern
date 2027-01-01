#!/usr/bin/env bash
#
# bootstrap-trust-skills.sh — re-vendor the proportionate-review /
# trust-infrastructure skills for this template from the single pin in
# .agents/trust-skills.version (ADR 0008).
#
# What it does (idempotent):
#   1. Reads the pin (commit SHA — upstream has no tags — plus source).
#      Clones `--depth 1` at that exact commit via a detached fetch.
#      Verifies the cloned HEAD equals the pinned commit.
#   2. Replaces .agents/trust-skills/ with ONLY the adopted skills
#      (10 of 18 upstream): root code-review, eval-integrity, recover,
#      skill-creator, ssot-check; field-skills claim-check, context-health,
#      decision-review, repo-health. Plus the upstream LICENSE (MIT) —
#      nothing else. session-management, reconcile, angel-diligence,
#      guest-circuit, social-preview, content-repurpose, interview-prep,
#      skill-audit and skill-eval are deliberately NOT vendored
#      (session-management: ADR 0008 rejected it — second memory home).
#   3. Prints a sha256 manifest of everything vendored for the reviewer.
#
# Flags: --dry-run (print the plan, change nothing, no network),
#        -h/--help.
#
# Rationale: ADR 0008 (advisory-only layer) and ADR 0006 (pins remain the
# truth). The corpus is committed to this repo; audit skills run offline
# from the vendored tree.
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

DRY_RUN=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help) sed -n '2,24p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "bootstrap: unknown flag: $arg (try --help)" >&2; exit 2 ;;
  esac
done

PIN_FILE=".agents/trust-skills.version"
DEST=".agents/trust-skills"
[ -f "$PIN_FILE" ] || { echo "bootstrap: pin file not found: $PIN_FILE" >&2; exit 2; }
COMMIT="$(sed -n '1p' "$PIN_FILE" | tr -d '[:space:]')"
SOURCE="$(sed -n 's/^source:[[:space:]]*//p' "$PIN_FILE" | tr -d '[:space:]')"
[ -n "$COMMIT" ] && [ -n "$SOURCE" ] || { echo "bootstrap: pin must carry commit and source" >&2; exit 2; }

note() { printf 'bootstrap: %s\n' "$*"; }
plan() { if [ "$DRY_RUN" = 1 ]; then printf '[dry-run] %s\n' "$*"; else printf 'bootstrap: %s\n' "$*"; fi; }

ROOT_SKILLS=(code-review eval-integrity recover skill-creator ssot-check)
FIELD_SKILLS=(claim-check context-health decision-review repo-health)

plan "pin: commit=$COMMIT source=$SOURCE"
plan "would re-vendor into $DEST/: root-> ${ROOT_SKILLS[*]}; field-skills-> ${FIELD_SKILLS[*]}; +LICENSE"

if [ "$DRY_RUN" = 1 ]; then
  note "dry-run complete — nothing changed (no network performed)"
  exit 0
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

note "fetching $SOURCE at $COMMIT"
git init -q "$TMP_DIR/src"
git -C "$TMP_DIR/src" remote add origin "$SOURCE"
(cd "$TMP_DIR/src" && git fetch --depth 1 -q origin "$COMMIT" && git checkout -q FETCH_HEAD) || {
  echo "bootstrap: fetch failed for commit $COMMIT from $SOURCE" >&2; exit 1; }
HAVE="$(git -C "$TMP_DIR/src" rev-parse HEAD)"
if [ "$HAVE" != "$COMMIT" ]; then
  echo "bootstrap: fetched $HAVE, pin says $COMMIT — refusing to vendor" >&2
  exit 1
fi
rm -rf "$TMP_DIR/src/.git"

rm -rf "$DEST"
mkdir -p "$DEST/field-skills"
cp -a "$TMP_DIR/src/LICENSE" "$DEST/LICENSE"
for s in "${ROOT_SKILLS[@]}"; do
  [ -d "$TMP_DIR/src/$s" ] || { echo "bootstrap: expected upstream skill missing: $s" >&2; exit 1; }
  cp -a "$TMP_DIR/src/$s" "$DEST/$s"
done
for s in "${FIELD_SKILLS[@]}"; do
  [ -d "$TMP_DIR/src/field-skills/skills/$s" ] || { echo "bootstrap: expected field skill missing: $s" >&2; exit 1; }
  cp -a "$TMP_DIR/src/field-skills/skills/$s" "$DEST/field-skills/$s"
done

note "vendored manifest (sha256):"
(cd "$DEST" && find . -type f | LC_ALL=C sort | xargs sha256sum)
COUNT="$(cd "$DEST" && find . -type f | wc -l | tr -d ' ')"
BYTES="$(cd "$DEST" && find . -type f -printf '%s\n' | awk '{s+=$1} END {print s}')"
note "done: $COUNT files, $BYTES bytes in $DEST/ (pin ${COMMIT:0:12})"

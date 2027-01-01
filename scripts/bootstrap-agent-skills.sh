#!/usr/bin/env bash
#
# bootstrap-agent-skills.sh — re-vendor the agent-skills corpus for this
# template from the single pin in .agents/agent-skills.version (ADR 0007).
#
# What it does (idempotent):
#   1. Reads the pin (tag + commit + source). Clones that tag `--depth 1`.
#      Verifies the cloned HEAD equals the pinned commit — a moved tag is a
#      hard stop, never a silent re-pin.
#   2. Replaces .agents/agent-skills/ with the pinned corpus, excluding
#      upstream CI (.github/), hooks/ (never wired here, ADR 0007),
#      docs/ (upstream dev docs), root meta files (upstream
#      AGENTS/CLAUDE/CONTRIBUTING) and upstream tests (*-test.*, *_test.*).
#      Kept: skills/, agents/, commands/, references/, evals/, scripts/
#      (eval runner included, test files excluded), LICENSE (MIT
#      attribution), and the inert JSON plugin manifests (plugin.json,
#      .claude-plugin/, .codex-plugin/, .agents/plugins/ — data only, never
#      wired into this template's host config; marketplace *adoption* is
#      still rejected, ADR 0007) plus .claude/commands/ + .claude/rules/
#      (upstream cross-runtime command parity is part of its offline gate;
#      copied as corpus data, never merged into this repo's .claude/).
#   3. Prints a sha256 manifest of everything vendored for the reviewer.
#
# Flags: --dry-run (print the plan, change nothing, no network),
#        -h/--help.
#
# Rationale: ADR 0007 (workflow-content layer, lazy loading) and
# ADR 0006 (pins remain the truth). The corpus is committed to this repo:
# CI evals run offline from the vendored tree — no network, no upstream
# artifact fetch at gate time.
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

PIN_FILE=".agents/agent-skills.version"
DEST=".agents/agent-skills"
[ -f "$PIN_FILE" ] || { echo "bootstrap: pin file not found: $PIN_FILE" >&2; exit 2; }
TAG="$(sed -n '1p' "$PIN_FILE" | tr -d '[:space:]')"
COMMIT="$(sed -n 's/^commit:[[:space:]]*//p' "$PIN_FILE" | tr -d '[:space:]')"
SOURCE="$(sed -n 's/^source:[[:space:]]*//p' "$PIN_FILE" | tr -d '[:space:]')"
[ -n "$TAG" ] && [ -n "$COMMIT" ] && [ -n "$SOURCE" ] || { echo "bootstrap: pin must carry tag, commit and source" >&2; exit 2; }

note() { printf 'bootstrap: %s\n' "$*"; }
plan() { if [ "$DRY_RUN" = 1 ]; then printf '[dry-run] %s\n' "$*"; else printf 'bootstrap: %s\n' "$*"; fi; }

plan "pin: tag=$TAG commit=$COMMIT source=$SOURCE"
plan "would re-vendor into $DEST/ (skills/ agents/ commands/ references/ evals/ scripts/ minus tests, plus LICENSE)"

if [ "$DRY_RUN" = 1 ]; then
  note "dry-run complete — nothing changed (no network performed)"
  exit 0
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

note "cloning $SOURCE tag $TAG"
git clone --depth 1 --branch "$TAG" "$SOURCE" "$TMP_DIR/src" >/dev/null 2>&1 || {
  echo "bootstrap: clone failed for tag $TAG from $SOURCE" >&2; exit 1; }
HAVE="$(git -C "$TMP_DIR/src" rev-parse HEAD)"
if [ "$HAVE" != "$COMMIT" ]; then
  echo "bootstrap: tag $TAG resolves to $HAVE, pin says $COMMIT — refusing to vendor a moved tag" >&2
  exit 1
fi
rm -rf "$TMP_DIR/src/.git"

rm -rf "$DEST"
mkdir -p "$DEST"
copy_dir() {  # copy_dir <name> [exclude-extended-regex]
  local name="$1"; local excl="${2:-}"
  if [ ! -d "$TMP_DIR/src/$name" ]; then echo "bootstrap: expected upstream dir missing: $name" >&2; exit 1; fi
  mkdir -p "$DEST/$name"
  if [ -n "$excl" ]; then
    (cd "$TMP_DIR/src/$name" && find . -type f -regextype posix-extended ! -regex "$excl" -print0 | tar --null -T - -cf -) | (cd "$DEST/$name" && tar -xf -)
  else
    cp -a "$TMP_DIR/src/$name/." "$DEST/$name/"
  fi
}
copy_dir skills
copy_dir agents
copy_dir commands
copy_dir references
copy_dir evals
copy_dir scripts '.*(-test|_test)\.[a-z]+$'
copy_dir .claude
copy_dir .gemini
copy_dir .claude-plugin
copy_dir .codex-plugin
cp "$TMP_DIR/src/plugin.json" "$DEST/plugin.json"
mkdir -p "$DEST/.agents"
cp -a "$TMP_DIR/src/.agents/plugins" "$DEST/.agents/plugins"
cp "$TMP_DIR/src/LICENSE" "$DEST/LICENSE"
[ -f "$TMP_DIR/src/LICENSE.md" ] && cp "$TMP_DIR/src/LICENSE.md" "$DEST/LICENSE.md"

note "vendored manifest (sha256):"
(cd "$DEST" && find . -type f | LC_ALL=C sort | xargs sha256sum)
COUNT="$(cd "$DEST" && find . -type f | wc -l | tr -d ' ')"
BYTES="$(cd "$DEST" && find . -type f -printf '%s\n' | awk '{s+=$1} END {print s}')"
note "done: $COUNT files, $BYTES bytes in $DEST/ (pin $TAG@${COMMIT:0:12})"

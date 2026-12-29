#!/usr/bin/env bash
#
# bootstrap-gsd.sh — install GSD Core and GSD Pi at the versions pinned in
# .agents/gsd-core.version and .agents/gsd-pi.version (the single home of
# each pin; bump there, never here). ADR 0003 records the rationale.
#
# What it does (idempotent):
#   1. GSD Core: runs the OFFICIAL installer at the pinned npm version,
#      project-local, for the Claude Code runtime by default
#      (`npx @opengsd/gsd-core@<pin> --claude --local`). Upstream requires
#      its installer (per-runtime transforms); never copy the source
#      agents/commands raw. Repeat --core-runtime <name> to also install
#      for other runtimes (pi, codex, opencode, cursor, copilot, ...).
#   2. GSD Pi: installs the pinned npm package with a global-style prefix
#      (default ~/.local/gsd-pi, override --pi-prefix or PI_PREFIX) and
#      verifies `gsd --version`. The full install's postinstall downloads
#      a browser-automation native binary; where that download is blocked
#      (restricted egress), it retries with --ignore-scripts and warns —
#      the core agent works without it, browser features degrade.
#
# Generated install trees and GSD workflow state are gitignored (see
# .gitignore): re-running this script regenerates them from the pins.
#
# Flags: --dry-run, --skip-core, --skip-pi, --core-runtime <name> (repeatable),
#        --pi-prefix <dir>, --pi-full (fail if the full GSD Pi install,
#        including its native binary download, cannot complete).
# Env:   PI_PREFIX (default ~/.local/gsd-pi).
#
# Requires: Node.js + npm/npx on PATH. Upstream declares Node >= 24 for
# GSD Core; Node 22 was observed to run the installer (engines is advisory
# at the npx layer) — prefer 24 where available. GSD Pi needs Node >= 22.19.
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

DRY_RUN=0
SKIP_CORE=0
SKIP_PI=0
PI_FULL=0
CORE_RUNTIMES=(claude)
PI_PREFIX="${PI_PREFIX:-$HOME/.local/gsd-pi}"

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --skip-core) SKIP_CORE=1 ;;
    --skip-pi) SKIP_PI=1 ;;
    --pi-full) PI_FULL=1 ;;
    --core-runtime)
      [ $# -ge 2 ] || { echo "bootstrap-gsd: --core-runtime needs a value" >&2; exit 2; }
      if [ "${CORE_RUNTIMES[*]}" = "claude" ] && [ "${#CORE_RUNTIMES[@]}" = 1 ]; then
        CORE_RUNTIMES=("$2")
      else
        CORE_RUNTIMES+=("$2")
      fi
      shift ;;
    --pi-prefix)
      [ $# -ge 2 ] || { echo "bootstrap-gsd: --pi-prefix needs a value" >&2; exit 2; }
      PI_PREFIX="$2"; shift ;;
    -h|--help) sed -n '2,30p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "bootstrap-gsd: unknown flag: $1 (try --help)" >&2; exit 2 ;;
  esac
  shift
done

read_pin() {
  # $1 = pin file; prints the tag (first line) and sets PIN_VER.
  PIN_TAG="$(head -n 1 "$1" | tr -d '[:space:]')"
  PIN_VER="${PIN_TAG#v}"
}

note() { printf 'bootstrap-gsd: %s\n' "$*"; }
warn() { printf 'bootstrap-gsd: WARNING: %s\n' "$*" >&2; }
plan() { if [ "$DRY_RUN" = 1 ]; then printf '[dry-run] %s\n' "$*"; else printf 'bootstrap-gsd: %s\n' "$*"; fi; }

command -v npx >/dev/null 2>&1 || { echo "bootstrap-gsd: npx not found — install Node.js >= 24 (see docs/research/0002-gsd-core-install-and-runtime-survey.md)" >&2; exit 2; }
command -v npm >/dev/null 2>&1 || { echo "bootstrap-gsd: npm not found — install Node.js >= 24" >&2; exit 2; }
NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
if [ "$NODE_MAJOR" -lt 24 ] 2>/dev/null; then
  warn "Node $(node --version 2>/dev/null) < 24: GSD Core declares engines >=24 (observed working on 22; prefer 24)"
fi

# --- 1. GSD Core (official installer, project-local) -------------------------
if [ "$SKIP_CORE" = 0 ]; then
  read_pin .agents/gsd-core.version
  note "GSD Core pin: $PIN_TAG (package @opengsd/gsd-core@$PIN_VER)"
  for rt in "${CORE_RUNTIMES[@]}"; do
    plan "installing GSD Core $PIN_VER for runtime '$rt' (local): npx --yes @opengsd/gsd-core@$PIN_VER --$rt --local"
    if [ "$DRY_RUN" = 0 ]; then
      npx --yes "@opengsd/gsd-core@$PIN_VER" "--$rt" --local
    fi
  done
  if [ "$DRY_RUN" = 0 ]; then
    for rt in "${CORE_RUNTIMES[@]}"; do
      case "$rt" in
        claude)
          have="$(cat .claude/gsd-core/VERSION 2>/dev/null || echo '')"
          if [ "$have" = "$PIN_VER" ]; then
            note "verified GSD Core claude-local payload VERSION == $PIN_VER"
          else
            warn "GSD Core claude-local VERSION is '$have', expected '$PIN_VER' — check .claude/gsd-core/"
          fi ;;
        *) note "runtime '$rt' installed; manifest-based verification is runtime-specific, see docs/research/0002-gsd-core-install-and-runtime-survey.md" ;;
      esac
    done
  fi
else
  note "skipping GSD Core (--skip-core)"
fi

# --- 2. GSD Pi (pinned npm prefix install) ------------------------------------
if [ "$SKIP_PI" = 0 ]; then
  read_pin .agents/gsd-pi.version
  note "GSD Pi pin: $PIN_TAG (package @opengsd/gsd-pi@$PIN_VER), prefix: $PI_PREFIX"
  plan "installing GSD Pi $PIN_VER: npm install -g --prefix $PI_PREFIX @opengsd/gsd-pi@$PIN_VER"
  if [ "$DRY_RUN" = 0 ]; then
    if ! npm install -g --prefix "$PI_PREFIX" --no-audit --no-fund "@opengsd/gsd-pi@$PIN_VER"; then
      if [ "$PI_FULL" = 1 ]; then
        echo "bootstrap-gsd: full GSD Pi install failed (--pi-full) — needs GitHub release access for its browser binary" >&2
        exit 1
      fi
      warn "full GSD Pi install failed (postinstall native-binary download blocked?) — retrying with --ignore-scripts (browser features degraded; see research 0003)"
      # A retry over the failed attempt leaves dist/bootstrap.js
      # non-executable (exit 126 on `gsd`): clean the package dir first.
      rm -rf "$PI_PREFIX/lib/node_modules/@opengsd/gsd-pi"
      npm install -g --prefix "$PI_PREFIX" --no-audit --no-fund --ignore-scripts "@opengsd/gsd-pi@$PIN_VER"
    fi
    [ -f "$PI_PREFIX/lib/node_modules/@opengsd/gsd-pi/dist/bootstrap.js" ] && \
      chmod +x "$PI_PREFIX/lib/node_modules/@opengsd/gsd-pi/dist/bootstrap.js" || true
    have="$("$PI_PREFIX/bin/gsd" --version 2>/dev/null | tail -n 1 | tr -d '[:space:]')"
    if [ "$have" = "$PIN_VER" ]; then
      note "verified: $PI_PREFIX/bin/gsd --version == $PIN_VER"
    else
      warn "gsd --version reported '$have', expected '$PIN_VER'"
      exit 1
    fi
    case ":$PATH:" in
      *":$PI_PREFIX/bin:"*) ;;
      *) warn "$PI_PREFIX/bin is not on PATH — add it to run 'gsd'" ;;
    esac
  fi
else
  note "skipping GSD Pi (--skip-pi)"
fi

if [ "$DRY_RUN" = 1 ]; then
  note "dry-run complete — nothing was installed"
else
  note "done. Restart your runtime to pick up GSD commands (e.g. /gsd-new-project), then see AGENTS.md."
fi

#!/usr/bin/env bash
# verify-gsd.sh — pin-vs-installed matrix for the five GSD tools (ADR 0005).
#
# Reads the single-home pins in .agents/gsd-*.version and compares each
# against the installed artifact in this environment:
#   Core    .claude/gsd-core/VERSION            (project-local install)
#   Path    .claude/skills/gsd-path/VERSION     (project-local install)
#   Pi      $PI_PREFIX/bin/gsd --version        (default ~/.local/gsd-pi)
#   Atlas   $ATLAS_PREFIX/bin/gsd-atlas --version (default ~/.local/gsd-atlas)
#   Browser $BROWSER_PREFIX/bin/gsd-browser --version (default ~/.local/gsd-browser)
#
# Statuses: OK (installed == pin) · MISSING (not installed — on-demand
# doctrine: warning only) · MISMATCH (installed but wrong version: fail)
# · DEGRADED (Browser wrapper present, native binary missing: fail unless
# GSD_ALLOW_BROWSER_WRAPPER=1). Exit 1 iff any MISMATCH/DEGRADED.
# Install with scripts/bootstrap-gsd.sh. See docs/research/0007.
set -u

cd "$(dirname "$0")/.." || exit 2
PI_PREFIX="${PI_PREFIX:-$HOME/.local/gsd-pi}"
ATLAS_PREFIX="${ATLAS_PREFIX:-$HOME/.local/gsd-atlas}"
BROWSER_PREFIX="${BROWSER_PREFIX:-$HOME/.local/gsd-browser}"
ALLOW_WRAPPER="${GSD_ALLOW_BROWSER_WRAPPER:-0}"

fail=0
pin_of() { head -n 1 ".agents/$1.version" 2>/dev/null | tr -d '[:space:]'; }

report() { # tool pin installed status
  printf '  %-8s pin=%-18s installed=%-24s %s\n' "$1" "$2" "$3" "$4"
}

check_file() { # tool pinfile-path
  local tool="$1" path="$2" pin have
  pin="$(pin_of "gsd-$tool")"; pin="${pin#v}"
  if [ -f "$path" ]; then
    have="$(tr -d '[:space:]' < "$path")"
    if [ "$have" = "$pin" ]; then report "$tool" "$pin" "$have" "OK";
    else report "$tool" "$pin" "$have" "MISMATCH"; fail=1; fi
  else
    report "$tool" "$pin" "-" "MISSING (install on demand: scripts/bootstrap-gsd.sh)"
  fi
}

check_cli() { # tool bin-path
  local tool="$1" bin="$2" pin out
  pin="$(pin_of "gsd-$tool")"; pin="${pin#v}"
  if [ -x "$bin" ]; then
    out="$("$bin" --version 2>&1 | head -n 1)"
    case "$out" in
      *"$pin"*) report "$tool" "$pin" "$out" "OK" ;;
      *"native binary is missing"*)
        if [ "$ALLOW_WRAPPER" = "1" ]; then
          report "$tool" "$pin" "wrapper-only" "DEGRADED (allowed by env)"
        else
          report "$tool" "$pin" "wrapper-only" "DEGRADED (native binary missing)"; fail=1
        fi ;;
      *) report "$tool" "$pin" "$out" "MISMATCH"; fail=1 ;;
    esac
  else
    report "$tool" "$pin" "-" "MISSING (install on demand: scripts/bootstrap-gsd.sh)"
  fi
}

echo "GSD pin-vs-installed matrix (ADR 0005):"
check_file core  ".claude/gsd-core/VERSION"
check_cli  pi    "$PI_PREFIX/bin/gsd"
check_file path  ".claude/skills/gsd-path/VERSION"
check_cli  atlas "$ATLAS_PREFIX/bin/gsd-atlas"
check_cli  browser "$BROWSER_PREFIX/bin/gsd-browser"

if [ "$fail" = 1 ]; then
  echo "verify-gsd: FAIL — fix mismatches/degradation (re-run scripts/bootstrap-gsd.sh at the pins) or set GSD_ALLOW_BROWSER_WRAPPER=1 where the sandbox egress is a known cause."
  exit 1
fi
echo "verify-gsd: OK — every present install matches its pin."
exit 0

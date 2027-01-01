---
type: Issue
title: Pending outside-sandbox verifications for pinned binaries
description: Track the residual local-machine verifications — full pinned installs and runtime smokes that the Arena sandbox cannot perform.
owner: arena-pattern maintainers
status: open
labels: [gsd, living-docs, verification]
timestamp: 2026-12-29T00:00:00Z
---

## Pending outside-sandbox verifications for pinned binaries

Everything pinned in this template is proven in CI, but a few verifications
can only run on a real dev machine (release-asset egress, a real agent
runtime session, Node 24 host). This issue exists so those residuals stay
visible instead of rotting as caveats in chat or commit messages.

### Scope

- Included: (1) Living Docs binary installed locally via
  `scripts/bootstrap-living-docs.sh` plus a local `living-docs check docs`
  (and review of any first-run `manage fmt` / `manage index` normalisation);
  (2) GSD Pi **full** install including its native browser binary;
  (3) GSD Core runtime activation smoke — restart the runtime after a
  local install and run a starter command in a scratch project, on Node 24;
  (4) if GSD Core is ever also installed globally on the machine, confirm
  the expected global-wins-local trigger behaviour consciously.
- (5) GSD Path live pipeline smoke in a real host session (idea to the
  first gate), and GSD Atlas indexing activation (build plus one answered
  question) on a host with Node >= 24.16;
- (6) GSD Browser skill-pack/MCP registration and one real automation run
  against a reachable Chrome/Chromium.
- Explicitly kept out: changing any pin (that is its own change); provider
  credentials or paid sessions beyond a minimal smoke.

### Decision

Assessment of the original caveat ("the binary only installs outside this
sandbox"), recorded so it is not re-litigated: **treated and documented,
with a local-verification residual.**

- Treated: enforcement is fail-open locally and hard in CI
  ([ADR 0002](../adr/0002-fail-open-precommit-and-advisory-fallback-checker.md));
  a fallback advisory checker covers binary-less sessions; the bootstrap
  has three install channels (release asset, npm, Cargo).
- Documented: research [0001](../research/0001-living-docs-upstream-install-survey.md)
  findings, ADR 0002 verification criteria, the constitution's pin
  non-negotiable, and CI runs proving the pinned binary downloads and the
  full check passes.
- Residual (this issue): the *local-machine* run of the same binary and
  check. CI proof does not substitute for the developer's own installation
  working end-to-end. The GSD items above were appended under the same
  pattern when GSD was adopted ([issue 0002](0002-adopt-gsd-core-and-gsd-pi.md))
  and extended again for Path/Atlas/Browser
  ([issue 0004](0004-adopt-gsd-path-atlas-and-browser-pinned-and-bootstrap-installed.md)).

### Acceptance

- A1 — On a dev machine: `scripts/bootstrap-living-docs.sh` completes with
  the binary installed; `living-docs check docs` exits 0 locally; any
  first-run normalisation diff is reviewed and either committed or closed
  as formatting with a note here.
- A2 — `scripts/bootstrap-gsd.sh` completes the **full** GSD Pi install
  (native browser binary present) and `gsd --version` equals the pin.
- A3 — Runtime smoke: after a Core local install and runtime restart, the
  starter command (`/gsd-new-project` or the Pi equivalent) runs in a
  scratch project on a Node 24 host; result recorded here.
- A4 — This issue is closed with the proof outputs summarised per item
  (commands, versions, dates) — the same proof standard as other issues.
- A5 — GSD trio activation: Path runs one gated phase in a real host
  session; Atlas `build` + one cited question succeed on Node >= 24.16;
  Browser's native binary is installed via the full bootstrap channel
  (--browser-full) and one automation run completes against a real
  Chrome/Chromium.

### Plan

Run the bootstrap scripts on the dev machine, execute A1–A3 exactly as
written, paste/summarise outputs into this issue's Outcome, then close.
No code changes are expected; if a step fails, that failure becomes a
troubleshoot row in the relevant research note in the same change.

### Update (2027-01-01) — CI-observed verification

The PR #10 `gsd-pins` block (run 53198556746, gsd-pins/verify PASS) is an
honest outside-sandbox observation for the pinned matrix: GSD Core install
smoke, Pi prefix install + `--version`, Path local install smoke (16
skills), Atlas prefix install + `--version` + `lang list`, Browser full
install (native binary present on the runner) + version check, and the
`verify-gsd` matrix — all green on `ubuntu-latest`. The `living-docs`
block also passes there (setup + binary verify + `living-docs check`
green).
Local (this sandbox, Node v22.22.3): `bootstrap-gsd.sh` installed Core
1.26.0, Pi 1.24.2, Path 1.7.1 and Atlas 0.1.0-alpha.1 from the pins
(`verify-gsd.sh`: all OK at pins; Browser wrapper-only/DEGRADED by egress —
`GSD_ALLOW_BROWSER_WRAPPER=1` prints OK; Living Docs binary still MISSING
locally). Remaining genuinely outside-sandbox items: Atlas `build` (Node
>= 24.16), Browser real automation run, Path live milestone loop, and a
provider-backed `gsd auto` session — all environment/provider-bound, none
mismatches in pins.

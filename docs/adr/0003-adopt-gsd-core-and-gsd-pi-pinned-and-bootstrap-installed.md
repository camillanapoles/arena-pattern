---
type: ADR
title: Adopt GSD Core and GSD Pi pinned and bootstrap-installed
description: Install both GSD projects at single-home pins via the bootstrap script, gitignore their generated trees and workflow state, and fix one authority rule per state directory.
owner: arena-pattern maintainers
status: Accepted
tags: [governance, gsd, installation]
timestamp: 2026-12-29T00:00:00Z
---

# 0003. Adopt GSD Core and GSD Pi pinned and bootstrap-installed

## Context

The template's origin note names GSD from day one; issue 0001 left its
adoption as an open question, and the maintainer has now directed that both
projects be adopted, each studied in isolation and installed. The surveys
(research [0002](../research/0002-gsd-core-install-and-runtime-survey.md) and
[0003](../research/0003-gsd-pi-install-and-runtime-survey.md)) show two
different shapes:

- **GSD Core** is a framework installed *into* a host runtime by its own
  installer, which transforms sources per runtime; raw copies are forbidden
  upstream. A project-local install generates ~20 MB of files per runtime.
- **GSD Pi** is a standalone agent binary installed per machine from npm
  (~779 MB installed tree in trial). Its full postinstall downloads a native
  browser binary that this sandbox cannot reach; `--ignore-scripts` works.

Both share one state directory with **opposite authority models**: GSD Core
treats modeled markdown as truth; GSD Pi treats its SQLite database as
truth and markdown as projections. Neither generated trees nor the upstream
sources (~125 MB each) can responsibly be committed — the same pin discipline
as Living Docs (ADR 0001) applies, adapted to installer-driven projects.

## Decision

We will adopt both projects as follows:

- **Single-home pins:** `.agents/gsd-core.version` (v1.26.0) and `.agents/gsd-pi.version` (v1.24.2) — tag, commit, source, npm package. Bumps happen there only, like the Living Docs pin.
- **`scripts/bootstrap-gsd.sh` installs both from the pins:** GSD Core via
  its official installer at the pinned version, project-local, defaulting
  to the Claude Code runtime (repeatable `--core-runtime` for pi/codex/…);
  GSD Pi via a pinned npm prefix install (default `~/.local/gsd-pi`),
  trying the full install first and falling back to `--ignore-scripts`
  with a loud warning when the native-binary download is blocked.
  `--dry-run` prints the plan; verification compares reported versions
  (payload VERSION file, `gsd --version`) against the pins.
- **Generated trees and GSD workflow state are gitignored**, never committed: the per-runtime install trees, the GSD state/backup directories, and everything under the project runtime config dirs except the tracked Living Docs settings file. In this template that state is regenerable scratch; a product repo may track GSD markdown deliberately (commit-before-switching then applies doubly).
- **Authority rule (the coexistence contract):** the Living Docs bundle in
  `docs/` remains the sole decision memory. GSD owns execution workflow
  state only. Exactly one authority per state directory: modeled markdown
  under GSD Core alone; the database under GSD Pi (markdown = projections,
  never hand-edited expecting import). Switching tools means commit first,
  then use the sync / doctor / migrate bridges — never edit the same
  modeled entity in both tools.
- **Pointers and CI:** `AGENTS.md` names both tools and this rule; a
  dedicated `gsd` workflow smoke-verifies the pins in CI (Node 24: Core
  local install + payload version, Pi prefix install + `gsd --version`).

**Rejected alternatives:**

- *Vendoring the raw upstream sources* — 125 MB repos, and GSD Core's
  installer transforms are mandatory (raw copies break schemas upstream).
- *Committing generated install trees* — ~20 MB per runtime and a 779 MB Pi
  tree, regenerated from pins on demand; committing forks the pin.
- *Tracking `@latest`* — every other tool here is pinned; the constitution
  forbids tracking moving refs for external tools.
- *Adopting only one of the two* — they are complementary (Core integrates
  into runtimes the developer already uses, including Pi; Pi is the mobile
  standalone agent), and the maintainer directed both.

## Consequences

**Easier / gained:**

- A cloned template gains a full spec-driven execution workflow in its
  runtimes with two commands (`bootstrap-living-docs.sh`, `bootstrap-gsd.sh`),
  all versions reproducible from three pin files.
- Living Docs memory and GSD execution state have a written boundary; the
  authority asymmetry is a named rule, not a surprise.

**Harder / accepted trade-offs:**

- Nothing GSD-shaped exists in a fresh clone until the bootstrap runs; the Pi prefix install costs real disk (~779 MB) per machine.
- Two authority models must be kept straight by every agent — mitigated by
  stating the rule in `AGENTS.md`, the glossary, and here.
- The full Pi install (browser native binary) cannot complete in restricted-egress sandboxes; the fallback is explicit and tracked in issue 0003.

**Follow-ups:**

- Dev-machine verifications (full Pi install, runtime activation smoke)
  tracked in [issue 0003](../issues/0003-pending-outside-sandbox-verifications-for-pinned-binaries.md).

## Verification

**Implementation impact:** `.agents/gsd-core.version`,
`.agents/gsd-pi.version`, `scripts/bootstrap-gsd.sh`, `.gitignore`,
`.github/workflows/gsd.yml`, `AGENTS.md`, `README.md`, `docs/` records.

**Verification criteria:**

- `scripts/bootstrap-gsd.sh --dry-run` prints the pinned plan, changes nothing.
- Real run: Core claude-local payload VERSION equals the pin, and
  `gsd --version` equals the Pi pin (both proven in this sandbox, Node 22;
  CI re-proves on Node 24).
- `git status` after install shows no generated files (all ignored).
- Fitness functions: `.github/workflows/gsd.yml` (pins) and
  `.github/workflows/living-docs.yml` (bundle still green).

# References

[1] [GSD Core — open-gsd/gsd-core](https://github.com/open-gsd/gsd-core). Available at: https://github.com/open-gsd/gsd-core. Accessed on: 2026-12-29.
[2] [GSD Pi — open-gsd/gsd-pi](https://github.com/open-gsd/gsd-pi). Available at: https://github.com/open-gsd/gsd-pi. Accessed on: 2026-12-29.
[3] [Install GSD Core on your runtime](https://raw.githubusercontent.com/open-gsd/gsd-core/next/docs/how-to/install-on-your-runtime.md). Available at: https://raw.githubusercontent.com/open-gsd/gsd-core/next/docs/how-to/install-on-your-runtime.md. Accessed on: 2026-12-29.

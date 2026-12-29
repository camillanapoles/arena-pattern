---
type: Issue
title: Map, govern, and verify the five GSD projects for continuous use
description: Verify all five pins against installs and docs, map them as one sequential workflow with Living Docs, and set continuous-use governance plus the clean-main doctrine for template replication.
owner: arena-pattern maintainers
status: closed
labels: [governance, gsd]
timestamp: 2026-12-29T00:00:00Z
---

## Map, govern, and verify the five GSD projects for continuous use

The maintainer directed: verify the documented/installed state of all
five GSD libraries; map them with Living Docs and connect them
functionally, in sequence; document everything so `main` carries complete
instructions, usage, and installation for the `gsd*` set as a reusable
template library; add governance rules for continuous per-activity use;
keep `main` clean (replication pattern, on-demand installs) while the dev
branch contemplates the full installation. Evidence:
[research 0007](../research/0007-gsd-five-project-functional-map-and-sequential-workflow.md);
decision:
[ADR 0005](../adr/0005-compose-the-five-gsd-projects-sequentially-and-govern-continuous-use.md);
ground: [constitution](../constitution.md) Amendment 4.

### Scope

- Included: pin-vs-installed verification matrix here and as
  `scripts/verify-gsd.sh` (plus its CI step); sequential functional map
  (research 0007 + architecture view); continuous-use rules in
  `AGENTS.md`; install/use instructions and clean-main doctrine in
  `README.md`; glossary terms; indexes; roll-up.
- Explicitly kept out: live activations on compliant hosts (Path smoke,
  Atlas build, Browser run — issue 0003); changing any pin; modifying the
  vendored Living Docs hooks.

### Decision

Made mid-work, recorded the moment each was taken:

- **Canonical order chosen:** Atlas orients → Path governs → Core
  executes → Pi standalone sessions → Browser verifies → bundle closes
  the loop. Matches each survey's role evidence; deviations allowed only
  with a recorded reason.
- **New architecture view instead of enlarging context:** the sequence
  gets its own view (`docs/architecture/gsd-stack.md`) with a pointer
  from system context — one diagram, one owner, per the index's rule.
- **Verify semantics:** MISSING is a warning (on-demand doctrine), but a
  present install at the wrong version is a failure, and a wrapper-only
  Browser is DEGRADED-failing unless `GSD_ALLOW_BROWSER_WRAPPER=1` —
  silent wrongness must be louder than honest absence.
- **Clean main proven, not just claimed:** `git ls-tree` on `origin/main`
  filtered for generated trees returned none before this change; the
  same check is an acceptance proof after it.

### Acceptance

- A1 — Matrix true here: Core/Pi/Path/Atlas installed == pins; Browser
  DEGRADED with documented cause. Proof: `scripts/verify-gsd.sh` output.
- A2 — Sequence documented end-to-end: research 0007, architecture view,
  AGENTS.md rules, README install/use section all describe the same loop.
  Proof: bundle fallback check + `living-docs check` in CI.
- A3 — Main stays clean: no generated GSD tree tracked. Proof:
  `git ls-tree` filter on the merged `main`.
- A4 — CI green including the new verify step; Browser native OK there.
  Proof: `gsd-pins` run on this change.
- A5 — Records conformant and wired: research 0007, ADR 0005, Amendment 4,
  glossary terms, architecture index, roll-up entries, indexes.

### Plan

Approach (unsliced): sync dev branch → verify matrix by hand → research
0007 + ADR 0005 → architecture view → verify script + CI step → AGENTS /
README / glossary / constitution wiring → validate → commit → PR → merge.

S1: research 0007 + ADR 0005 + issue 0005 | files: `docs/research/`, `docs/adr/`, `docs/issues/` | after: A5 (decision half)
S2: architecture view + verify script + CI step | files: `docs/architecture/`, `scripts/`, `.github/` | after: A1, A4
S3: AGENTS rules, README instructions, glossary, Amendment 4, indexes | files: `AGENTS.md`, `README.md`, `docs/` | after: A2, A3, A5

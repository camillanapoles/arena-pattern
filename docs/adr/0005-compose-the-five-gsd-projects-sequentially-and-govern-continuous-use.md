---
type: ADR
title: Compose the five GSD projects sequentially and govern continuous use
description: One canonical activity sequence across Atlas, Path, Core, Pi, and Browser; per-activity governance rules; clean main as replication pattern with on-demand installs; pin-vs-installed verification in the dev loop and CI.
owner: arena-pattern maintainers
status: Accepted
tags: [governance, gsd, installation]
timestamp: 2026-12-29T00:00:00Z
---

# 0005. Compose the five GSD projects sequentially and govern continuous use

## Context

The five tools were adopted individually (ADR 0003, ADR 0004; surveys
[0002](../research/0002-gsd-core-install-and-runtime-survey.md)–
[0006](../research/0006-gsd-browser-install-and-automation-survey.md)) and
verified installed at their pins (
[research 0007](../research/0007-gsd-five-project-functional-map-and-sequential-workflow.md)).
What was missing: a functional map of how they compose in one activity,
rules for continuous use in projects generated from this template, and a
restated boundary for what `main` is. The maintainer directed: map and
connect the five in sequence with Living Docs, document everything,
govern continuous `gsd*` use per activity, keep `main` clean (replication
pattern, installs on demand) while the dev branch carries the full
installation.

## Decision

We will adopt one canonical sequence and its governance:

- **Sequential composition (the loop):** Atlas orients → Path governs
  gated milestones → Core executes by default → Pi runs standalone
  sessions → Browser verifies UI-affecting work → the bundle records
  evidence and decisions. Skipping a stage is allowed; skipping silently
  is not (record why, in the issue).
- **Continuous-use rules (in `AGENTS.md`):** map before touching code;
  milestone work through Path gates; Core default execution, Pi for
  standalone/review sessions, commit before switching tools; Browser
  evidence required for UI-affecting changes; verify pin-vs-installed
  (`scripts/verify-gsd.sh`) before relying on GSD tools in a session;
  nothing generated ever committed; durable decisions land in `docs/`,
  never only in tool state.
- **Clean `main` doctrine:** `main` tracks only the replication pattern —
  pins, bootstrap/verify scripts, hooks, instructions, and this bundle.
  Installations are on demand per project (`scripts/bootstrap-gsd.sh`
  from the pins). The dev branch is where the full installation is
  exercised; its generated trees stay gitignored there too.
- **Verification:** `scripts/verify-gsd.sh` prints the pin-vs-installed
  matrix (OK / MISSING / MISMATCH / DEGRADED) and fails on mismatches and
  on a wrapper-only Browser unless explicitly allowed; the `gsd-pins`
  workflow runs it after its install steps.

**Rejected alternatives:**

- *Free-form per-session tool choice* — the drift this template exists to
  prevent; the sequence is the default, deviations recorded.
- *Committing installed trees to `main`* — breaks the clean replication
  pattern and forks regenerable artifacts (rejected already in ADR 0004).
- *One mega-tool instead of five* — each project owns a distinct stage;
  the surveys show non-overlapping state authorities.

## Consequences

**Easier / gained:**

- A new project generated from this template inherits a complete,
  pre-defined GSD installation library: scripts, instructions, hooks,
  pins, and usage rules — install on demand, verify in one command.
- Sessions start from a known-good matrix instead of rediscovering which
  tool does what, in which order.

**Harder / accepted trade-offs:**

- The sequence is discipline, not magic: stages can be skipped only with a
  recorded reason, which costs a line per activity.
- Atlas remains alpha and Browser's native binary remains environment-
  dependent; the matrix keeps both states visible instead of surprising.

**Follow-ups:**

- Dev-machine activations in
  [issue 0003](../issues/0003-pending-outside-sandbox-verifications-for-pinned-binaries.md)
  (Path live smoke, Atlas build on Node >= 24.16, Browser registration
  and a real run).

## Verification

**Implementation impact:** `scripts/verify-gsd.sh`, `.github/workflows/gsd.yml`
(verify step), `docs/architecture/gsd-stack.md` (+ index, context pointer),
`AGENTS.md` (continuous-use rules), `README.md` (install/use section),
this ADR, research 0007, issue 0005, constitution Amendment 4, glossary.

**Verification criteria:**

- `scripts/verify-gsd.sh` here prints Core/Pi/Path/Atlas OK at pins and
  Browser DEGRADED with the documented sandbox cause (exit 1 by design;
  0 with `GSD_ALLOW_BROWSER_WRAPPER=1`).
- CI `gsd-pins` green including the verify step (all five OK on the
  runner, Browser native present); `living-docs check` green.
- `git ls-tree` on the resulting `main`: still no generated GSD tree.
- Fitness functions: `.github/workflows/gsd.yml`, `.github/workflows/living-docs.yml`.

# References

[1] [GSD Core — open-gsd/gsd-core](https://github.com/open-gsd/gsd-core). Available at: https://github.com/open-gsd/gsd-core. Accessed on: 2026-12-29.
[2] [GSD Path — open-gsd/gsd-path](https://github.com/open-gsd/gsd-path). Available at: https://github.com/open-gsd/gsd-path. Accessed on: 2026-12-29.
[3] [GSD Atlas — open-gsd/gsd-atlas](https://github.com/open-gsd/gsd-atlas). Available at: https://github.com/open-gsd/gsd-atlas. Accessed on: 2026-12-29.
[4] [GSD Browser — open-gsd/gsd-browser](https://github.com/open-gsd/gsd-browser). Available at: https://github.com/open-gsd/gsd-browser. Accessed on: 2026-12-29.

## Review (as of 2027-01-01)

Reviewed with `decision-review` (trust-skills corpus,
[ADR 0008](0008-adopt-proportionate-review-skills.md)). Review cutoff:
2027-01-01T00:00Z. Only records available at decision time (2026-12-29)
plus today's observable evidence were used. **Recommendation: keep —
re-check at the next horizon.**

| Assumption (at decision) | Prediction | Metric / window | Observed (2027-01-01) | Implication |
|---|---|---|---|---|
| The loop is adopted as written in `AGENTS.md` | every activity exercises Atlas→Path→Core→Pi→Browser in order | skip-silently rate per activity | Not measurable here: this template has not yet generated a child project; zero recorded silent skips in this repo; research 0009 audit found the ritual intact | too early — do not score failure |
| Pin-vs-installed verification catches drift | matrix prints OK/MISSING/MISMATCH and CI enforces | `scripts/verify-gsd.sh`; `gsd-pins` CI | Re-run today: all five GSD tools + living-docs report MISSING in this sandbox (clean replication pattern holds; nothing generated in the index), none MISMATCH — exactly the designed behavior; CI remains the place where the full-install matrix runs (issue 0003 residual) | on track |
| Clean `main` survives automation | no generated tree ever committed | `git ls-tree` on main; pr-gate blocks | Holds through the 2026-12-30/2027-01-01 adoption PRs: vendored corpora are pinned snapshots, `tmp/` clones never tracked (`.git/info/exclude` line 9), zero GSD/Living Docs install trees committed | on track |
| Browser evidence required for UI work pays off | no UI change merges without it | none observable in this repo yet (no UI code) | No UI activity to observe; obligation stands in the rules | inconclusive |

**Process quality:** sound — sequence argued from per-tool surveys (research
0002–0007), single-home pins, CI enforcement, recorded skip discipline.
**Outcome quality:** insufficient population (n≈1 template, 0 child projects)
and the pre-registered horizon (first template release, after issue 0003
residuals land) has not arrived.

**Smallest reversible next step:** apply this same addendum discipline to
the first generated child project — run `verify-gsd.sh` there and record the
matrix in that project's first issue, instead of changing the sequence now.
**Cost of waiting:** confidence stays anecdotal; nothing becomes harder to
change later. **Owner:** arena-pattern maintainers. **Next review:**
2027-02-01 or the first child-project release, whichever is later; trigger
for early review: any silent skip recorded, any MISMATCH in CI, or issue
0003 residuals closing. **Newly proposed thresholds (labelled):** treat two
recorded silent skips in two different child projects as the signal to
revisit the sequence (proposed today, not in force). Historical record
above is unchanged.

---
type: Issue
title: Lego-block PR automation with sha256 cache and opt-in automerge
description: Replace always-run workflows with modular reusable blocks behind a changed-only plan, sha256 cache locked to green main, single-comment gate, opt-in automerge, lib tags, and symmetric Living Docs/GSD library coverage in main.
owner: arena-pattern maintainers
status: closed
labels: [automation, governance]
timestamp: 2026-12-29T00:00:00Z
---

## Lego-block PR automation with sha256 cache and opt-in automerge

Directed flow: plan → tasks over a changed-only matrix → gate (verdict +
single comment) → automerge opt-in; sha256 cache of inputs; green-main
block lock; modular pipeline of lego blocks with guaranteed reuse of
stored, sha256-verified blocks; automated testing, evaluation, and merge
in GitHub Actions; tags for the libs. Companion direction: `main` carries
both libraries (Living Docs and GSD) as install/config/reuse structure,
while the dev branch continues with applications installed. Evidence:
[research 0008](../research/0008-pr-automation-lego-blocks-and-sha256-cache-survey.md);
decision:
[ADR 0006](../adr/0006-lego-block-pr-automation-with-sha256-cache-and-opt-in-automerge.md);
ground: [constitution](../constitution.md) Amendment 5.

### Scope

- Included: reusable block workflows + push callers + `pr-gate`
  orchestrator (plan/gate comment/automerge job); sha256-keyed cache
  restores with verify-after-restore and green-only saves; six annotated
  `lib/*@*` tags on `main`; `automerge` repo label; living-docs row in
  the verify matrix; architecture view, AGENTS/README/glossary/
  constitution wiring; the automerge mechanism proven on this very PR.
- Explicitly kept out: branch-protection settings (documented manual
  step); scheduled full runs (follow-up in ADR 0006); any pin change.

### Decision

Made mid-work, recorded the moment each was taken:

- **Two blocks, names preserved:** existing check names (`check`,
  `verify`) survive on push-to-main callers; PRs gain the single `gate`
  verdict instead of two always-on checks.
- **Cache trust model:** keys hash the inputs (pins + bootstraps);
  restores re-verified against pins; saves gated on green. A stale block
  can waste time, never silently pass.
- **Automerge safety rails:** label opt-in + same-repo + non-draft +
  gate-green; merge commit; `GITHUB_TOKEN` no-retrigger limitation
  documented rather than worked around with PATs.
- **Lib tags as provenance:** `lib/<name>@<version>` annotated tags on
  the `main` commit carrying the pins; bumped together with pin changes.
- **Verify symmetry:** the matrix script now covers Living Docs beside
  the GSD five, closing the audit gap in research 0008.

### Acceptance

- A1 — Blocks + gate live: this PR runs plan → touched blocks → one
  updated-in-place verdict comment. Proof: gate run + comment on the PR.
- A2 — Changed-only economics: untouched areas show `skipped` in the
  comment; a workflows-touching change runs both blocks. Proof: comment
  matrix + local plan-mapping exercise.
- A3 — Automerge end-to-end: adding the `automerge` label to this PR
  merges it without further human action. Proof: PR merged state +
  merge commit author metadata.
- A4 — Main stays clean and symmetric: no generated tree on the merged
  `main`; both libs' pins/scripts/instructions present; six lib tags
  resolve on the remote. Proof: `git ls-tree` filter; `git tag -l`.
- A5 — Records conformant and wired: research 0008, ADR 0006, Amendment
  5, architecture view, glossary terms, AGENTS/README pointers, indexes.

### Plan

Approach (unsliced): sync dev branch → lib tags + label → blocks refactored
from the two workflows → pr-gate orchestrator → verify-matrix symmetry →
local validation (YAML, plan logic, matrix) → records → commit → PR →
gate watch → label → automerge proof.

S1: tags/label + workflows + verify symmetry | files: `.github/workflows/`, `scripts/` | after: A4
S2: research 0008 + ADR 0006 + issue 0006 + view + wiring | files: `docs/`, `AGENTS.md`, `README.md` | after: A5
S3: PR gate run, single comment, automerge-label merge proof | files: (remote) | after: A1, A2, A3

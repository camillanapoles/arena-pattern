---
type: ADR
title: Lego-block PR automation with sha256 cache and opt-in automerge
description: Modular reusable workflow blocks selected by a changed-only plan, sha256-keyed caches locked to green main, one verdict comment, label-gated automerge, and lib tags as block provenance.
owner: arena-pattern maintainers
status: Accepted
tags: [automation, ci, governance]
timestamp: 2026-12-29T00:00:00Z
---

# 0006. Lego-block PR automation with sha256 cache and opt-in automerge

## Context

Phase 4 left two always-run workflows (full doc gate; five npm installs
on every PR and push) with verdicts buried in job logs — no monitoring
loop, no reuse of unchanged work, no automation. The maintainer directed
the flow **plan → tasks (changed-only matrix) → gate (verdict + single
comment) → automerge opt-in**, with sha256-of-inputs cache, a green-main
block lock, modular lego construction, automated test/evaluation/merge
in GitHub Actions, and tags for the libs. Evidence:
[research 0008](../research/0008-pr-automation-lego-blocks-and-sha256-cache-survey.md).

## Decision

We will build the pipeline as composable blocks:

- **Blocks (reusable workflows):** `block-living-docs` (job `check`) and
  `block-gsd-pins` (job `verify`) under `.github/workflows/`, called by
  push-to-main callers (existing workflow names/checks preserved) and by
  the PR gate. Each block is independently green or red.
- **Plan (changed-only matrix):** `pr-gate.yml` diffs base..head and runs
  a block only when its inputs changed (mapping in the workflow; workflow
  files themselves trigger both; an unexplained change falls back to the
  cheap living-docs floor). Jobs cancel superseded runs per PR.
- **Cache lock:** npm cache, the Living Docs binary, and the Pi/Atlas/
  Browser prefixes are cached with keys derived from the sha256 of their
  inputs (pins + bootstrap scripts). Saves happen only on green runs;
  restores are re-verified against the pins before use. Cache accelerates;
  pins remain truth. Trusted blocks thus originate from green `main`.
- **Gate:** one `gate` job posts a single verdict comment (marker
  `arena-pattern:pr-gate`, updated in place) listing each block's
  decision/result and lib tags; caller failure or cancellation reddens
  the verdict, skipped blocks pass with note.
- **Automerge opt-in:** the `automerge` label (repo label, human-applied)
  lets the final job merge-commit same-repo, non-draft PRs once the gate
  is green. No label, no merge — autonomy is granted per PR, never by
  default. Documented limitation: `GITHUB_TOKEN`-triggered merges do not
  re-trigger push CI; the gate already proved the content.
- **Lib tags:** annotated `lib/<name>@<version>` tags on `main` mark each
  block composition (created for all six libs at adoption; bumped with
  pins). `main` carries both libraries symmetrically: Living Docs (pin,
  corpus, bootstrap, hooks) and the GSD stack (pins, bootstrap, verify) —
  the verify matrix now covers all six rows.

**Rejected alternatives:**

- *Keeping two always-run workflows* — the cost and noise this replaces.
- *Auto-merge without a label* — opt-in per PR is the maintainer's consent
  surface; default-autonomous merging was not directed.
- *Committing built blocks to the repo* — binaries/prefixes in git break
  the clean-main doctrine (Amendment 4); cache + tags give provenance
  without polluting the tree.
- *Matrix via path filters on separate workflows* — duplicate triggers,
  no single verdict; one plan-gated caller is the monitor.

## Consequences

**Easier / gained:**

- PRs pay only for what changed; repeat runs reuse sha256-verified blocks
  from green main (faster feedback, less registry/network load).
- One comment answers "is it green, what ran, which lib versions" —
  evaluation and merge become automatic once opted in.

**Harder / accepted trade-offs:**

- More moving parts (plan mapping, cache keys) — mitigated by the mapping
  living in one workflow and the floor rule preferring a cheap extra block.
- A bot merge may skip the push-to-main run (token limitation); the next
  natural push rebuilds `main` blocks. Hardening `main` still wants the
  manual branch-protection step (README).

**Follow-ups:**

- Enable branch protection requiring `gate` (repo setting, documented).
- Consider a scheduled weekly full-matrix run so untouched blocks still
  get exercised on `main` cadence.

## Verification

**Implementation impact:** `.github/workflows/block-living-docs.yml`,
`block-gsd-pins.yml`, `pr-gate.yml`; `living-docs.yml`/`gsd.yml` become
push callers; `scripts/verify-gsd.sh` gains the living-docs row; six
remote `lib/*@*` tags; `automerge` repo label; docs (this ADR, research
0008, issue 0006, architecture view, constitution Amendment 5, glossary,
`AGENTS.md`, `README.md`).

**Verification criteria:**

- This PR's first gate run: single comment appears with matrix+verdict;
  both blocks the change touches run; checks green.
- Adding the `automerge` label merges this PR with no further human
  action (the end-to-end proof), and `main` still contains no generated
  tree.
- Local proofs: workflow YAML parses; plan mapping exercised against the
  real diff; verify matrix prints six rows.
- Fitness functions: `.github/workflows/pr-gate.yml`, `.github/workflows/living-docs.yml`, `.github/workflows/gsd.yml`.

---
type: ADR
title: Adopt proportionate-review skills as an advisory layer
description: Adds the conorbronsdon/agent-skills proportionate-review collection (decision-review, eval-integrity, ssot-check required; code-review, repo-health, context-health recommended; claim-check, recover, skill-creator optional) as a pinned, advisory-only layer; session-management rejected.
status: Accepted
tags: [agent-skills, automation, orchestration, ssot, vendoring]
timestamp: 2027-01-01T00:00:00Z
---

# 0008. Adopt proportionate-review skills as an advisory layer

## Status

Accepted (ratified 2027-01-01 by owner directive to build the full automatic
workflow harness; delivery tracked by
[issue 0009](../issues/0009-adopt-proportionate-review-integration.md), now closed).
Evidence and per-skill judgment in
[research 0011](../research/0011-proportionate-review-skills-upstream-evaluation.md).

## Context

The arena-pattern template already governs decision memory (Living Docs) and
execution (GSD), and [ADR 0007](0007-adopt-agent-skills-as-workflow-layer.md)
(Proposed) adds addyosmani/agent-skills as the phase-content layer. The owner
asked for the remaining gap to be closed: **proportionate-review / trust
infrastructure**. The upstream that ships exactly the requested skills is
`conorbronsdon/agent-skills` (MIT, created 2026-03, pushed 2027-01-01, 11★,
single maintainer, Python stdlib tools, weekly drift CI on the upstream side).
It is much smaller and less adopted than addyosmani/agent-skills, so it is
adopted **advisory-only** — it extends review and audit coverage, it never
becomes a required gate.

## Decision

Adopt a **pinned, advisory-only** advisory layer vendored from the pinned
commit (the upstream has no tags):

1. Pin: `.agents/trust-skills.version` (commit SHA + retrieval date; GSD-pin
   format). Corpus vendored to `.agents/trust-skills/` by a
   `scripts/bootstrap-trust-skills.sh` (git clone of the pinned commit —
   release assets/`gh` artifacts are not published); never edited in place;
   upstream root `AGENTS.md`, hooks and the ClawHub publishing manifest are
   not copied.
2. Adoption tiers and roles:
   - **Required (advisory cadence):** `decision-review` at GSD Path milestone
     close (ADR review-horizon addendum, appended, historical records intact);
     `eval-integrity` on eval-harness changes and eval-claiming PRs; `ssot-check`
     as a changed-only, report-only drift scan of value-copies in
     docs/README/pins (first run is a one-time `.ssot.yaml` discovery needing
     owner approval of the manifest).
   - **Recommended (opt-in cadence):** `code-review` for high-stakes changes
     only — auth/deps/CI/deploy/credential/publish paths — two independent
     reviewers from different model families bound to the exact commit
     (complements, never replaces, `/ship` fan-out); `repo-health` on release/
     maintenance rounds; `context-health` as a CI advisory byte/line budget
     report on `AGENTS.md`/`CLAUDE.md` and skill roots.
   - **Optional (user-invoked):** `claim-check` before publishing numbers;
     `recover` for worktree/branch hygiene; `skill-creator` when this repo
     authors its own skill.
   - **Rejected:** `session-management` — it creates a second memory home
     (`state/current.md`, `sessions/`, `decisions.md`) outside the bundle,
     violating the constitution's one-home-per-fact rule and ADR 0005/0006.
     GSD Pi + the session ritual cover cross-session warmth.
3. Nothing in this layer is a required status check. Everything emits reports
   or appended records; automerge remains the only merge automation and stays
   opt-in. No upstream hooks are wired; no `.ssot.yaml` is written without the
   owner's explicit approval of its proposed contents.
4. When ratified, the orchestration contract (AGENTS.md `## Orchestration`)
   gains exactly three bullets: (a) audits are read-only and advisory,
   (b) personas/reviewers never outrank the human merger, (c) the
   addyosmani corpus supplies phase content, this corpus supplies review
   audits — neither is a router.
5. Rollback: remove the pin, the bootstrap, the vendored tree and the advisory
   workflow jobs; revert the AGENTS.md orchestration bullets; the rest of the
   stack is untouched.

## Alternatives rejected

- **Make ssot-check/code-review required CI gates** — violates fail-open
  local enforcement (ADR 0002) and gives an 11★ single-maintainer corpus
  veto power over merges; reports only.
- **Adopt upstream's `.ssot.yaml` wholesale** — its facts are upstream-specific
  (podcast sponsorship, benchmark repos); a fresh manifest must be discovered
  for this repo and approved by the owner.
- **Adopt `session-management` for cross-session memory** — see Context and
  the constitution; rejected.
- **Do nothing** — leaves ADR review horizons unverified, eval-claims
  unaudited, and prose value-copies (counts, versions, prices) unaudited.
- **Fold into ADR 0007** — different upstream, different trust class,
  different cadence; one ADR per expensive-to-reverse choice.

## Consequences

- Positive: decision horizons get closed; eval claims become auditable;
  numeric drift across docs becomes visible; high-stakes merges gain a
  second-family review receipt; `AGENTS.md` budget becomes measurable.
- Negative / risks: second corpus to pin/bump (upstream has no tags →
  commit-SHA pin, higher operational care); single maintainer (mitigate:
  vendored snapshot, review diffs like any third-party code, no auto-merge of
  bumps); ssot-check false positives on intentionally-different values
  (dated snapshots, targets) → manifest `note:` fields and reviewer judgment;
  context-health estimates are not proof of truncation → always labelled
  advisory.
- Delivery note (2027-01-01): delivered — pin `.agents/trust-skills.version`
  (commit `da169592a09675183638ba82963025730d79eef3`, no upstream tags) +
  `scripts/bootstrap-trust-skills.sh` (vendored `.agents/trust-skills/`,
  adopted skills only; `session-management` and 8 other skills excluded;
  LICENSE kept; sha256 manifest; idempotent). Advisory legs `ssot-check` /
  `context-health` report-only in `pr-gate.yml` (`continue-on-error`,
  excluded from the verdict); `.ssot.yaml` owner-approved (one fact, three
  copies, all match — `scripts/check-ssot.py --strict` clean); context-health
  report clean (AGENTS.md 9,819 B / 181 L after the orchestration section);
  decision-review addendum appended to ADR 0005; eval-integrity addendum
  appended to research 0010 (VERDICT: valid as adoption gate, not benchmark
  evidence). Fallback checker OK.

## Addendum (2027-01-01) — weekly cadence adopted (owner directive "fix all")

Decision-review protocol applied to the open cadence question carried in
research 0011 (whether the weekly repo-health/drift loop needed separate
ratification). Original assumption: the loop could stay manual without
drift going silent. Current evidence: the corpora are vendored and
sha256-manifested (bootstraps verified byte-identical on re-vendor);
upstream runs its own weekly drift CI; the owner's 2027-01-01 directive
("fix all") explicitly authorizes closing the remaining residuals, this one
included; the failure mode of a cron here is bounded (read-only, one
tracking issue on integrity failure, no merge/push).

**Recommendation: adopt the weekly loop.** Implemented as
`.github/workflows/weekly-health.yml` (Mon 07:21 UTC + `workflow_dispatch`):
corpus integrity (re-vendor + `git diff`, opens ONE tracking issue on
drift), Tier-2 heartbeat (`--min-rank1 95`), the three advisory reports
into the job summary, and pin-freshness vs upstream (informational, never
auto-bumps). Explicitly rejected: leaving the loop manual; failing the
weekly workflow on drift (report via issue instead); any auto-bump or
auto-merge. **Smallest reversible next step / rollback:** delete the
workflow (or disable the schedule) — no other state exists. **Cost of
waiting:** upstream changes surface only when someone remembers. **Owner:**
arena-pattern maintainers. **Next review:** 2027-02-01; trigger for early
review: any weekly-health issue opened or a pin bump.
Historical record above is unchanged.

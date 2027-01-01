---
type: Issue
title: Adopt proportionate-review advisory layer (conorbronsdon/agent-skills)
description: Pin, vendor and wire the proportionate-review advisory layer per ADR 0008 — required (decision-review, eval-integrity, ssot-check), recommended (code-review, repo-health, context-health), optional (claim-check, recover, skill-creator); session-management rejected.
status: Open
tags: [agent-skills, automation, orchestration, ssot]
timestamp: 2027-01-01T01:00:00Z
---

# 0009. Adopt proportionate-review advisory layer

## Why now

Completes the orchestration: ADR 0007 (addyosmani phase content, Proposed)
covers *how work is done*; this issue covers *how merged work is audited and
reviewed*. Blocked on [ADR 0008](../adr/0008-adopt-proportionate-review-skills.md)
ratification. Design evidence:
[research 0011](../research/0011-proportionate-review-skills-upstream-evaluation.md).

## Scope / Non-goals

- In scope: pin + bootstrap + vendored tree under `.agents/trust-skills/`;
  advisory workflow legs; AGENTS.md orchestration bullets; `.ssot.yaml`
  discovery (owner-approved); decision-review addendum smoke test; fallback
  checker + `living-docs check`.
- Non-goals: no required checks; no session-management; no upstream hooks; no
  ClawHub publishing; the clone stays in `tmp/` until S1 re-vendors it; no
  edits to `.agents/skills/` or `.agents/agent-skills/`.

## Stories

### S1 — Pin + bootstrap `.agents/trust-skills/`

Record the pinned commit SHA of `conorbronsdon/agent-skills` (current HEAD at
adoption time; determine it with `git ls-remote https://github.com/conorbronsdon/agent-skills main` —
do not copy SHAs from notes) in `.agents/trust-skills.version` (GSD-pin
format with date). Add `scripts/bootstrap-trust-skills.sh <pin>`: clone
`--depth 1` of the pinned SHA into `.agents/trust-skills/` (only the 10
adopted skill directories + root LICENSE; skip `angel-diligence`,
`content-repurpose`, `guest-circuit`, `interview-prep`, `reconcile`,
`skill-audit`, `skill-eval`, `social-preview`, `session-management`). Delete
nothing under `.agents/skills/`. Acceptance: bootstrap on a fresh checkout
produces exactly the pinned tree; sha256 spot-checks of three skills match the
clone used for evaluation.

### S2 — Advisory workflow legs

Add to `pr-gate.yml` two **advisory** legs (report-only, `continue-on-error:
true`, never fail): `block-ssot-check` (diff-scoped docs value-copy scan,
must exit 0 with report or UNVERIFIED) and `block-context-health` (byte/line
budget report for `AGENTS.md`, `CLAUDE.md`, `.agents/skills/*/SKILL.md`).
Both only when files changed. TDD-commit per leg like ADR 0006's block
discipline.

### S3 — `.ssot.yaml` discovery (owner-gated)

Run `ssot-check discover` locally against the repo; produce the proposed
manifest; **owner reviews and approves every fact entry** before it is
committed. Monotonic flags off for subscribers/stars; version facts (e.g.
references to pinned versions in prose) allowed only with `note:` counting
conventions. Acceptance: approved manifest committed; `ssot-check check`
reports clean (or each mismatch dispositioned as "intentional/dated").

### S4 — Smoke: one decision-review addendum + eval-integrity dry run

1. Pick one existing Accepted ADR with a review horizon (e.g. ADR 0005 GSD
   pinning after one template release) and append a dated `## Review (as of
   YYYY-MM-DD)` addendum using the decision-review protocol: original
   assumptions vs observed, process vs outcome, one recommendation, smallest
   reversible step, next review date. Keep all prior sections intact.
2. Run `eval-integrity` (inline, single auditor — no subagents needed for
   this repo) against the addyosmani Tier-2 harness claim recorded in
   research 0010; attach the scored verdict to research 0010 as an addendum.
Acceptance: addendum present, historical sections unchanged; verdict file
references `file:line` evidence; `living-docs check docs` passes;
`check-bundle-fallback.py` OK.

### S5 — Orchestration wording + indexes

`AGENTS.md` `## Orchestration` gains the three advisory-layer bullets (ADR
0008 §4). Update `docs/architecture/` target view only after S1–S4 land.
research 0011 / ADR 0008 / issue 0009 added to indexes; `references.md` gains
the conorbronsdon URLs (done in this PR). Acceptance: AGENTS.md < 200 lines /
< 25,000 bytes (context-health report stays green or the buffer is extracted
link-out as context-health recommends).

## Acceptance (global)

A1. `tmp/conorbronsdon-agent-skills` never committed; clone re-derived from
pin, not copied from `tmp/`.
A2. Zero required checks added; both advisory legs green-or-reportOnly.
A3. `.ssot.yaml` present only with owner approval; every fact has `note:` for
counting conventions where ambiguous.
A4. session-management absent from the vendored tree; `state/` absent from the
repo.
A5. decision-review addendum exists on ≥1 Accepted ADR; historical content
unchanged (diff shows only additions).
A6. `check-bundle-fallback.py docs` OK; `living-docs check docs` OK (when
binary available, else noted as residual under issue 0003).
A7. All new records English; indexes + references updated; no direct edits to
`.agents/skills/`.

## Troubleshoot log

- (none yet — to be filled during execution)

## Related

[ADR 0008](../adr/0008-adopt-proportionate-review-skills.md) ·
[research 0011](../research/0011-proportionate-review-skills-upstream-evaluation.md) ·
[ADR 0007](../adr/0007-adopt-agent-skills-as-workflow-layer.md) ·
[issue 0008](0008-adopt-agent-skills-integration.md) (addyosmani track; independent) ·
[issue 0003](0003-pending-outside-sandbox-verifications-for-pinned-binaries.md) (residual verification)

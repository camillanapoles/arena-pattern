---
type: Issue
title: Adopt agent-skills integration (ADR 0007)
description: Execute the agent-skills adoption decided in ADR 0007 Proposed — pin, bootstrap, CI eval block, lazy-loading orchestration, and runtime smoke — without touching the tmp clone.
owner: arena-pattern maintainers
status: open
labels: [agent-skills, orchestration, gsd, ci]
blocked_by: []
timestamp: 2027-01-01T00:00:00Z
---

# 0008. Adopt agent-skills integration (ADR 0007)

Implements [ADR 0007](../adr/0007-adopt-agent-skills-as-workflow-layer.md)
(currently Proposed — **do not start until ratified**). Evidence and criteria
in [research 0010](../research/0010-agent-skills-upstream-evaluation.md).

### Scope

- Included: (1) `.agents/agent-skills.version` pin (tag `v0.6.22` + commit)
  and `scripts/bootstrap-agent-skills.sh` re-vendoring the pinned git tag
  into `.agents/agent-skills/` (or the agreed harness-neutral path),
  excluding upstream CI/tests, with a printed manifest for review; (2)
  `block-agent-skills-evals.yml` reusable workflow running upstream
  `validate-*` + Tier-2 evals with `--min-rank1 95`, wired into
  `pr-gate.yml`'s plan as the `agent_skills` leg and into the push-to-main
  callers; (3) `AGENTS.md` orchestration section update binding the three
  layers (Living Docs memory → GSD execution → agent-skills phase content)
  and the `/ship` fan-out-only persona rule; (4) optional
  `docs/architecture/orchestration.md` view only if the structure changes;
  (5) local/CI proof and a runtime smoke checklist.
- Explicitly kept out: copying upstream `AGENTS.md`/`CLAUDE.md` into the
  repo root; wiring `hooks/session-start.sh`; Tier-3 behavioral evals in
  required checks; any change to the five GSD pins or the Living Docs pin;
  committing or pushing `tmp/agent-skills` (it must never enter the index);
  amending the constitution.

### Decision

Deferred to [ADR 0007](../adr/0007-adopt-agent-skills-as-workflow-layer.md):
adopt as the workflow-content layer only, pinned and vendored, GSD remains
execution authority, Living Docs remains sole memory. The alternative not
taken: plugin marketplace / submodule / `npx skills add` / partial catalog —
all rejected there for the reasons recorded.

### Acceptance

- A1: `.agents/agent-skills.version` exists, carries tag `v0.6.22` and the
  commit, and `scripts/bootstrap-agent-skills.sh` reproduces the vendored
  corpus deterministically on a clean checkout (rerun is idempotent;
  `git status` clean afterwards except the intended new files).
- A2: CI block `block-agent-skills-evals.yml` exists, is callable, runs
  Tier-2 evals offline in < 2 minutes, and the pr-gate plan selects it only
  when the pin/bootstrap/eval inputs changed (proven by both matrix legs in
  one PR run).
- A3: `AGENTS.md` carries the three-layer orchestration with the persona
  fan-out-only rule, and `git status` shows no upstream root files committed
  (`AGENTS.md` upstream, `hooks/session-start.sh` stay untracked).
- A4: `living-docs check docs` (or, offline, the advisory fallback checker)
  passes with ADR 0007 flipped to Accepted and the indexes updated in the
  same change.
- A5: `tmp/agent-skills/` remains ignored and absent from `git ls-files`;
  `git check-ignore -v tmp/agent-skills` still matches; no commit or PR
  contains upstream files outside the agreed vendored path.
- A6: A full local smoke: one scratch task driven through
  `/agent-skills:spec → plan → build → test → review` (or the GSD-equivalent
  sequence) with the vendored skills actually activated, evidence pasted into
  this issue's Outcome.
- A7: Rollback path verified: removing the block from the plan, the pin, and
  the vendored tree (plus one `git revert`) restores the pre-change state —
  documented in this issue's Outcome.

### Plan

Open with the approach, citing the acceptance bullets: the pin + bootstrap
pattern is copied from `scripts/bootstrap-living-docs.sh` (A1), the CI block
is copied from `block-living-docs.yml` with the eval runner swapped in (A2),
the orchestration wording is added to `AGENTS.md` next to the GSD continuous
rule (A3), and docs/index truthfulness is kept by the same-change index
update (A4). Slice ledger:
S1: pin + bootstrap | files: `.agents/agent-skills.version`, `scripts/bootstrap-agent-skills.sh`, `.agents/agent-skills/` | after: ADR 0007 Accepted
S2: CI lego block + pr-gate leg | files: `.github/workflows/block-agent-skills-evals.yml`, `.github/workflows/pr-gate.yml`, `scripts/check-*` if needed | after: S1
S3: orchestration docs | files: `AGENTS.md` (+ architecture view only if structure changes) | after: S1
S4: smoke + outcome | files: this issue body | after: S2, S3

### Outcome

(Pending — filled when the adoption lands. The `tmp/agent-skills/` clone is
already verified disposable: `.git/` removed, `tmp/` excluded from tracking.)

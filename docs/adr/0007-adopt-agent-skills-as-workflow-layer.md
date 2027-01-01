---
type: ADR
title: Adopt addyosmani/agent-skills as the engineering-workflow layer
description: Adds agent-skills 0.6.22 as a pinned, vendored corpus supplying phase content and review personas for the GSD stack, kept out of the memory layer and gated by an offline eval block in pr-gate.
status: Accepted
tags: [agent-skills, gsd, orchestration, vendoring]
timestamp: 2027-01-01T00:00:00Z
---

# 0007. Adopt addyosmani/agent-skills as the engineering-workflow layer

## Status

Accepted (ratified 2027-01-01 by owner directive to build the full automatic
workflow harness; delivery tracked by
[issue 0008](../issues/0008-adopt-agent-skills-integration.md), open for the A6 runtime-smoke residual).
Evidence in [research 0010](../research/0010-agent-skills-upstream-evaluation.md)
(Addendum 2027-01-01: eval-integrity audit of the Tier-2 evidence). Tag
corrected to the real upstream tag `0.6.22` (no `v` prefix) — see research
0010 Troubleshoot.

## Context

The template composes two layers: Living Docs (decision memory, gates, one
home per fact) and the five GSD tools (Atlas orients, Path governs milestones,
Core executes, Pi standalone sessions, Browser verifies). Neither ships
*senior-engineering process content*: what spec to write, how to review, when
to TDD, how to ship safely. A 2027-01-01 evaluation cloned `addyosmani/agent-skills`
`0.6.22` in isolation (`tmp/`, never committed) and executed its own gates:
Tier-2 evals 172/172 green, rank-1 routing 100%, all validators passing,
26 skills + 5 personas + 10 commands, MIT license. The environment has no
agent-harness plugins of its own; the pin-and-vendor discipline already
proven for Living Docs is the right containment shape.

## Decision

Adopt `addyosmani/agent-skills` **only** as the workflow-content layer, under
the existing pin discipline:

1. One pin: `.agents/agent-skills.version` (tag + commit, GSD-pin format).
   The corpus is vendored into `.claude/`-adjacent harness-neutral paths by a
   new `scripts/bootstrap-agent-skills.sh` (re-fetching the pinned **git tag**,
   not release assets, which are egress-blocked here), mirroring
   `bootstrap-living-docs.sh`. Never edit vendored files in place; never
   commit upstream `AGENTS.md`/`CLAUDE.md`/`hooks/session-start.sh`.
2. Harness entry points: Claude Code via namespace
   (`/agent-skills:spec`, …) or direct skill activation; hosts without those
   commands load individual skills by description. Exactly one router per
   host (GSD Core in Claude Code); the upstream session-start hook is **not**
   wired.
3. Skills load lazily — never the whole corpus at once; the meta-skill
   (`using-agent-skills`) or host-native routing selects at most the 1–2
   skills a task needs. Partial-catalog vendoring is rejected because the
   rank-1 eval contract assumes all 26 descriptions are present.
4. GSD remains the execution authority; agent-skills supplies what each
   phase does: Atlas orients (map) → Path sets the milestone gates → Core
   executes (TDD, incremental slices) → Browser verifies → review fans out
   the three `/ship` personas in parallel with one merged verdict → Living
   Docs records the decision. Personas never call personas; there is no
   persona-router.
5. A new lego block `block-agent-skills-evals.yml` joins the pr-gate plan as
   the `agent_skills` matrix leg, running the six upstream validators + Tier-2
   evals with `--min-rank1 95`, offline and cacheless: the vendored corpus
   committed to this repo IS the artifact, so nothing is downloaded or cached
   at gate time (unlike the binary/npx blocks of ADR 0006, whose inputs are
   external packages). Only `scripts/bootstrap-agent-skills.sh` plus the pin
   file may ever change what the block verifies.
6. Tier-3 behavioral evals stay opt-in (tokens, `claude` CLI) and are never a
   required check; they feed issue 0003-class local verification, not PRs.
7. The upstream clone in `tmp/agent-skills/` is disposable: adoption
   re-fetches from the pin; `tmp/` stays untracked and unpushed.

## Alternatives rejected

- **Plugin marketplace install** (`/plugin marketplace add …`): session-local,
  unpinned on disk, bypasses the sha-keyed cache/re-verify-on-restore design
  of ADR 0006; `main` would stop being the clean replication pattern.
- **Git submodule**: preserves upstream identity but introduces a second git
  shape inside the repo, duplicates what the pin files already single-home,
  and is not re-verifiable in CI without extra machinery.
- **`npx skills add` at adoption time**: network at runtime, no pin, no
  cache block; violates "Pin every external tool and skill".
- **Cherry-pick a subset of skills**: breaks the eval contract (rank-1
  routing is catalog-relative) and strands shared references; revisit only
  if bundle size ever becomes a real constraint.
- **Do nothing**: leaves GSD+Living Docs strong on state and memory but
  empty on process content — the actual gap the user asked to close.

## Consequences

- Positive: one governed entry point per phase; deterministic routing proof
  in CI; personas available for `/ship`-style fan-out; GSD milestone gates
  unchanged; Living Docs remains the sole memory (ADR 0005/0006 intact).
- Negative / risks: a sixth pin to bump; upstream churn; context cost of
  7.6k skill lines (mitigated by lazy loading); possible contributor
  confusion between `/agent-skills:review` and built-in `/review`
  (namespace required); upstream-specific CI (`ubuntu-latest`, Node 24)
  duplicated in our block until shared.
- Validation: pr-gate green with the new block; `verify-gsd.sh` unchanged;
  `living-docs check docs` green after this file lands; eval rank-1 ≥ 95%
  on every pin bump; runtime smoke checklist in issue 0008.

## Delivery note (2027-01-01)

Delivered: pin `.agents/agent-skills.version` (tag `0.6.22`, commit
`abeb209c43eb9fff62ab078d48c16d8d11d6257c`) + `scripts/bootstrap-agent-skills.sh`
(vendored corpus `.agents/agent-skills/`, 258 files / ~1 MB, sha256 manifest,
idempotent re-vendor, upstream tests/CI/hooks/root AGENTS.md excluded,
plugin manifests + command parity dirs kept as inert data);
`block-agent-skills-evals.yml` reusable workflow (offline, cacheless,
validators + Tier-2 `--min-rank1 95`) called by `agent-skills.yml` (push to
main) and by the `pr-gate` `agent_skills` matrix leg; orchestration section
added to `AGENTS.md`; architecture view `docs/architecture/orchestration.md`.
Local proof: all six upstream validators PASS, Tier-2 PASS (172/172, rank-1
100%, re-run from the vendored tree in 0.08s), Wilson LB 0.9674 ≥ 0.95.

## Validation

- `python3 scripts/check-bundle-fallback.py docs` must pass with this ADR
  present (OK, 2027-01-01); `living-docs check docs` pending the pinned
  binary (residual, issue 0003).
- Residual: interactive runtime smoke with a live agent harness remains
  tracked in issue 0003's class of outside-sandbox verification; Tier-2
  deterministic proof is in place and enforced in CI.

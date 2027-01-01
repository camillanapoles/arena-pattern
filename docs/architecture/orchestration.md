---
type: Architecture View
title: Automatic workflow harness (orchestration)
description: The end-to-end automatic workflow harness — session ritual → GSD routes → lazily loaded agent-skills phase content → risk-tiered review → changed-only pr-gate lego blocks (agent-skills evals required, ssot-check/context-health advisory) → push-to-main callers → Living Docs memory, with the cadence loops that close decision horizons.
kind: component
timestamp: 2027-01-01T00:00:00Z
---

# Automatic workflow harness

One diagram for the whole machine. Consult this to see who owns what and
which step runs automatically. Decisions:
[ADR 0007](../adr/0007-adopt-agent-skills-as-workflow-layer.md) (workflow-
content layer) and
[ADR 0008](../adr/0008-adopt-proportionate-review-skills.md) (advisory-only
proportionate-review layer); evaluation evidence:
[research 0010](../research/0010-agent-skills-upstream-evaluation.md) and
[research 0011](../research/0011-proportionate-review-skills-upstream-evaluation.md).
Hand-maintained view: update it in the same change as any wiring move.

```mermaid
flowchart TD
    subgraph SESSION["Session — user drives"]
      R["Session ritual<br/>constitution → records → verify-gsd"] --> ROUTE{Route}
      ROUTE -->|milestone-shaped| PATH["GSD Path — gated pipeline<br/>(close: decision-review addendum)"]
      ROUTE -->|other work| CORE["GSD Core (default)<br/>GSD Pi (standalone)"]
    end
    subgraph CONTENT["Phase content — .agents/agent-skills @ 0.6.22 (ADR 0007)"]
      CORE --> LAZY["1–2 skills loaded lazily per task"]
      LAZY --> TDD["incremental-implementation + test-driven-development…<br/>(never the whole corpus in one session)"]
    end
    subgraph REVIEW["Review & merge"]
      TDD --> TIER{Risk tier}
      TIER -->|routine| SHIP["/ship — personas fan out:<br/>code-reviewer ∥ security-auditor ∥ test-engineer<br/>→ ONE merged verdict (personas never self-invoke)"]
      TIER -->|high-stakes:<br/>auth · CI · deps · deploy · publish| TIER2["trust-skills code-review — exact-commit packet<br/>two independent reviewers, different families<br/>adversarial / operational lenses → receipt"]
      SHIP --> LDGATE["Living Docs gate<br/>same-change records (fail-open local, hard in CI)"]
      TIER2 --> LDGATE
    end
    subgraph PRGATE["pr-gate — changed-only, sha256-keyed (ADR 0006)"]
      LDGATE --> PLAN[plan]
      PLAN --> BL1["block-living-docs — required"]
      PLAN --> BL2["block-gsd-pins — required"]
      PLAN --> BL3["block-agent-skills-evals — required<br/>upstream validators + Tier-2 · --min-rank1 95 · offline"]
      PLAN -. advisory .-> SSOT["ssot-check — report-only<br/>.ssot.yaml value-copy drift (scripts/check-ssot.py)"]
      PLAN -. advisory .-> CTX["context-health — report-only<br/>AGENTS.md/CLAUDE.md byte/line budget (scripts/report-context-health.py)"]
    end
    PLAN2["push to main"] --> CALLER1["living-docs.yml"]
    PLAN2 --> CALLER2["gsd.yml"]
    PLAN2 --> CALLER3["agent-skills.yml"]
    LDGATE --> PLAN2
    CALLER1 & CALLER2 & CALLER3 --> BUNDLE["Living Docs bundle — the sole memory<br/>constitution → ADRs → issues → code"]
    subgraph CADENCE["Cadence loops (advisory; weekly-health.yml Mon 07:21 UTC + on-demand)"]
      WEEKLY["weekly-health.yml: corpus integrity + Tier-2 heartbeat + advisory reports + pin freshness"] --> BUNDLE
      CLOSE["milestone close → decision-review<br/>vs ADR review horizons"] --> BUNDLE
      EVALCH["eval-harness or eval-claiming PR → eval-integrity audit<br/>(verdict reported in PR, never blocks)"] --> BUNDLE
      PUB["publishing numbers → claim-check"] --> BUNDLE
    end
```

## Reading the machine

- **Three layers, one owner each; no layer routes another.** Living Docs
  owns memory and the record gate; GSD owns execution state and order;
  agent-skills owns phase content; trust-skills owns audits. There is no
  "router" — the user (slash command or GSD phase) is the only
  orchestrator.
- **Automatic ≠ authority.** The required blocks can only fail on their
  own recorded criteria (missing doc trail, pin/tag mismatch, falling
  under the eval rank-1 floor). The advisory legs always exit 0. Nothing
  automatic edits code, docs or pins; nothing automatic merges — only the
  `automerge` label does, unchanged.
- **The two corpora are vendored, pinned, and never edited in place.**
  `scripts/bootstrap-agent-skills.sh` pins tag `0.6.22` (commit
  `abeb209c…`); `scripts/bootstrap-trust-skills.sh` pins commit
  `da16959…` (upstream has no tags). Both print a sha256 manifest for
  review. Bumps move the pin and the corpus in one change.
- **Trust tiers:** addyosmani corpus — MIT, ~128k★, upstream-eval-gated,
  usable as the `/ship` routine path; conorbronsdon corpus — MIT, 11★,
  single maintainer — advisory and high-stakes-only, never a required
  gate (ADR 0008).
- **Not wired (by decision):** upstream hooks (`session-start.sh`),
  upstream root `AGENTS.md`/`CLAUDE.md`, upstream `session-management`
  (second memory home — rejected), ClawHub publishing, marketplace
  install.
- **Weekly cadence** is implemented by `.github/workflows/weekly-health.yml`
  (Mondays 07:21 UTC, `workflow_dispatch` too): integrity re-vendor+diff,
  Tier-2 heartbeat, advisory reports, pin-freshness note; drift opens one
  tracking issue and never merges (ADR 0008 addendum 2027-01-01).

## Failure modes and where they land

| Symptom | First place to look | Record it in |
|---|---|---|
| pr-gate red on `block-agent-skills-evals` | `.agents/agent-skills.version` vs vendored corpus drift; upstream Tier-2 failure | issue for the change + research if systemic |
| pr-gate comment shows ssot-check DRIFT | intentional dated copy vs real stale version | `.ssot.yaml` note fields; issue if a bump is owed |
| context-health report shows AGENTS.md near cap | extract a section link-out (ADR 0002 pattern) | relevant issue |
| decision horizon missed | `decision-review` addendum overdue | the ADR under review |
| eval claim challenged | `eval-integrity` verdict in the PR | the research note backing the claim |

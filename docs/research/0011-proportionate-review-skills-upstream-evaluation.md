---
type: Research
title: conorbronsdon/agent-skills (proportionate-review skills) upstream evaluation and automatic workflow harness design
description: Evidence-backed evaluation of conorbronsdon/agent-skills v-latest (10 named skills, required/recommended/optional) and the resulting automatic workflow harness design unifying Living Docs, GSD, addyosmani/agent-skills and this collection.
status: Accepted
tags: [agent-skills, automation, evaluation, orchestration, ssot]
timestamp: 2027-01-01T00:00:00Z
---

# 0011. Proportionate-review skills upstream evaluation and the automatic workflow harness

## Question

The owner asked for integration of the following tiering (verbatim from the
request): `required: [decision-review, eval-integrity, ssot-check]`,
`recommended: [code-review, repo-health, context-health]`,
`optional: [claim-check, recover, skill-creator, session-management]` — and for
the resulting **automatic workflow harness**. Which upstream provides these,
what is it worth, what must be adopted, what must not, and how does the harness
wire everything together automatically? Feeds
[ADR 0008](../adr/0008-adopt-proportionate-review-skills.md) and
[issue 0009](../issues/0009-adopt-proportionate-review-integration.md).

## Method

2027-01-01, in this environment: located the collection at
`github.com/conorbronsdon/agent-skills` (the only upstream containing exactly
these names) and cloned it `--depth 1` into `tmp/conorbronsdon-agent-skills/`
— isolated the same way as the addyosmani clone (`.git/` removed; `tmp/`
covered by the local `.git/info/exclude` rule; nothing can be committed or
pushed). Read: identity via the GitHub API (MIT, created 2026-03-26, pushed
2027-01-01, **11 stars, 2 forks, single maintainer**, default branch `main`,
~2 MB, Python). Read every named skill's `SKILL.md`, the field-skills
installer and README, the ClawHub publishing manifest (`clawhub.yml`), the
upstream SSOT pinning manifest (`.ssot.yaml`), and the Skill Checks CI workflow
(regression tests + pinned `context-drift` comparator + weekly schedule).
Cross-checked for name collisions against the 26 addyosmani/agent-skills and
the 5 GSD pins. Verified the environment carries no local harness plugins
(again: nothing in `~/.claude`, `~/.agents`, or env). No upstream code was
executed beyond reading; the Python tools are stdlib-only (≥ 3.9) and were not
run against this repo.

**Provenance note:** the required/recommended/optional tiering is the owner's
classification; no such grouping exists in the upstream repo (`clawhub.yml`,
`.ssot.yaml`, and READMEs list skills but do not tier them). This note
evaluates the skills under that tiering.

## Findings

| Skill | Tier (owner) | Upstream location | What it actually does | Fit for arena-pattern | Confidence |
|---|---|---|---|---|---|
| `decision-review` | required | `field-skills/skills/decision-review/` | Revisits a past decision against later evidence: freezes the original record, builds an assumption→prediction→observed table, separates process quality from outcome, returns keep/adjust/reverse with the smallest reversible next step. | **Strongest fit.** No current ritual revisits an Accepted ADR after its horizon. Natural complement to Living Docs ADR + GSD milestone close. | high |
| `eval-integrity` | required | root `eval-integrity/` | 7-dimension audit of an eval/benchmark repo (pre-registration, contamination, holdout hygiene, judge validity, statistical honesty, reproducibility, leaderboard exclusions), PRESENT/PARTIAL/ABSENT/UNVERIFIED with file:line evidence; subagents parallelized, merge into one scored verdict; audit-only, never edits. | Real audit lens for eval claims — directly relevant to the proposed `block-agent-skills-evals` CI block and to evaluating published eval results (incl. addyosmani's 100% rank-1 claim) rather than to routine code PRs. | high |
| `ssot-check` | required | root `ssot-check/` | Discovers fact-copies (numbers, prices, versions) across docs, writes a `.ssot.yaml` manifest (one canonical + copies, regex extraction), then audits drift on every run; deliberately model-invocable pre-commit; fixes proposed as diffs only. | Complements Living Docs drift detection: Living Docs checks *record structure and links*; ssot-check checks *values repeated in prose*. Not a replacement, not a blocker — advisory. | high |
| `code-review` | recommended | root `code-review/` | Risk-tiered PR review (Docs / Parsed text / Code / High-stakes): exact-commit packet, independent reviewer from a **different model family** (or fresh no-tools same-family only for Docs tier), adversarial/operational/reference lenses in parallel, merge gated to explicit request, findings bound to HEAD with receipts; Copilot lane needs explicit permission and is never the sign-off. | Different mechanism from addyosmani's `code-review-and-quality` (5-axis rubric) and from GSD review. Genuinely useful for **high-stakes** changes (auth, CI, deps, deploy) — exactly where this repo's PR gate already carries the most risk. Adds the "review ≠ sign-off same-family" discipline. | high |
| `repo-health` | recommended | `field-skills/skills/repo-health/` | "What a new user would encounter": install route on paper + clean-install test, version consistency (CLI/tag/changelog), README link/demo freshness, CI-vs-reviewed-commit; portfolio table, ranked by first-install breakage. | Good periodic (release/maintenance) check; issue 0003-class residual-verification companion; not per-commit. | high |
| `context-health` | recommended | `field-skills/skills/context-health/` | Diagnoses missing/truncated/conflicting context: traces instruction order root→cwd, measures budget against presets (Claude: first 200 lines / 25,000 bytes; Codex: 32,768 bytes incl. separators), labels estimates, proposes moving index entries above the cut. | Directly measurable against this repo: `AGENTS.md` is large and growing; this is the only tool offered here that quantifies that. Advisory, no edits. | high |
| `claim-check` | optional | `field-skills/skills/claim-check/` | Atomic-claim fact verification (Supported/Overstated/Contradicted/Unresolved) with source locators; ships `scripts/change.py` for exact relative/pp recomputation. | Useful before publishing artifacts that cite numbers (README claims, research notes, launch posts for the template). Rarely triggered in day-to-day template work. | high |
| `recover` | optional | root `recover/` | Scans orphaned worktrees / stale branches / partial sessions; read-only by default, cleanup gated on approval; skips base-dependent decisions without a verified default branch. | Safe, matches this repo's GSD-Pi/worktree reality. | high |
| `skill-creator` | optional | root `skill-creator/` | Scaffolds a new Claude Code skill from a recurring task: invocation-scope decision first, frontmatter spec snapshot (warns if >90 days), description-as-context-budget discipline, live-spec test. | Useful only if this repo authors its own skills (possible future: an arena-pattern-specific skill). User-invoked. | high |
| `session-management` | optional (owner) | root `session-management/` | Four commands (`start`/`end`/`update`/`today`) maintaining `state/current.md`, `sessions/*.md`, decision log, heartbeat — a **second memory system** beside the repo. | **Rejected as specified.** Violates the constitution ("one home per fact"), duplicates Living Docs (decision memory) and GSD Pi (session state), and `state/current-log.md`/`decisions.md` would become an unindexed memory home invisible to `living-docs check`. Its freshness/staleness checks only add value already covered by the session ritual + `/today`-like GSD Pi flows. | high |

Additional observations:

- The collection's own engineering is unusually disciplined for its size:
  `.ssot.yaml` pins adapted upstream copies by sha256 and never auto-refreshes
  hashes; CI (`Skill checks`) runs unittest suites, a pinned validator, and a
  weekly scheduled drift job; ClawHub manifest versions are bumped deliberately.
  Its process rigor is *higher than its adoption signal* (11★) suggests, and
  lower in breadth than addyosmani/agent-skills (MIT, 128k★, eval-gated).
- No release tags; installation is `git clone` / `install.sh` / Python stdlib
  (≥3.9) for field-skills; no network needed at install time.
- Real overlaps: addyosmani `code-review-and-quality` vs `code-review`
  (different mechanism, complementary tiers); ssot-check vs
  `living-docs-drift` (structure/links vs prose values). Neither blocks the
  other when roles are stated, as above.
- The upstream carries one skill with `disable-model-invocation: true`
  (session-management — user-only) and one deliberately model-invocable
  pre-commit skill (ssot-check). If adopted, ssot-check must be advisory; an
  auto-editing pre-commit gate would violate fail-open local enforcement (ADR
  0002).

## Judgment (verdict per tier + automatic workflow harness)

**Adopt, advisory-only, as a third vendored layer — never a required gate:**

- ✅ `decision-review` (required) — wire as the *ADR review horizon* step:
  GSD Path milestone close → decision-review addendum appended to the ADR
  (or a research note when inconclusive). This closes the loop
  research → decision → outcome that the trail currently opens but never
  verifies.
- ✅ `eval-integrity` (required) — run on (a) any change touching an eval
  harness, (b) any PR making an eval claim in docs/research; report verdict
  in the PR/issue comment, never block CI.
- ✅ `ssot-check` (required) — advisory pre-commit/CI report over `docs/`,
  README, pins and version strings. First bootstrap is a one-time `.ssot.yaml`
  discover + owner approval; afterwards `check` runs changed-only in pr-gate.
  Advisory, never blocking (fail-open local per ADR 0002).
- ✅ `code-review` (recommended) — high-stakes path only: changes touching
  auth/CI/dependencies/deploy/credential or publish paths trigger the
  risk-tier protocol (two independent reviewers, different families,
  exact-commit receipt) before merge. Complements the `automerge` opt-in;
  `/ship` fan-out stays for routine code.
- ✅ `repo-health` (recommended) — periodic, not per-PR: release/maintenance
  rounds and before claiming "clone and it works" in the template README.
- ✅ `context-health` (recommended) — CI advisory byte/line budget report on
  `AGENTS.md`/`CLAUDE.md` and skill roots; surfaces truncation risk before an
  agent silently drops instructions.
- ✅ `claim-check`, `recover`, `skill-creator` (optional) — on-demand tools,
  user-invoked; claim-check before publishing numbers; recover for worktree
  hygiene; skill-creator when the repo authors its own skill.
- ❌ `session-management` — do not adopt. Second memory home; violates
  constitution non-negotiables and ADR 0005/0006 authority boundaries. If the
  owner wants cross-session warmth, GSD Pi session state + the session ritual
  already serve it.

**Non-goals:** no new required status check; no auto-edits from ssot-check; no
`state/` directory; no upstream hooks wired; no copying of upstream root
`AGENTS.md`; the `tmp/` clone is disposable and re-vendored from a pinned
commit on adoption (it has no tags — the pin records the commit SHA).

**The automatic workflow harness** (proposed; ratified by ADR 0008):

```mermaid
flowchart TD
    subgraph SESSION["Session (user-in-the-loop)"]
      R[Session ritual: constitution + records + verify-gsd] --> G{Route}
      G -->|GSD Path gate| M[Milestone plan/gates]
      G -->|Core phase| C[GSD Core execution]
    end
    subgraph PHASE["Phase content (addyosmani/agent-skills, lazy)"]
      C --> S[1-2 skills loaded on demand]
      S --> TDD[incremental-implementation + test-driven-development]
      S --> FE[frontend-ui-engineering / api-and-interface-design / …]
    end
    subgraph REVIEW["Review & merge"]
      TDD --> RV{Risk tier}
      RV -->|routine| FANOUT[/ ship fan-out: code-reviewer + security-auditor + test-engineer → one merged verdict/]
      RV -->|high-stakes| TIER2[conorbronsdon code-review: exact-commit packet, 2 independent reviewers, different families, lenses]
      FANOUT --> LD[Living Docs gate: docs-first records, advisory ssot-check report]
      TIER2 --> LD
    end
    subgraph CI["GitHub Actions (pr-gate lego blocks, changed-only)"]
      LD --> PLAN[plan]
      PLAN --> BL1[block-living-docs]
      PLAN --> BL2[block-gsd-pins]
      PLAN -->|if ratified| BL3[block-agent-skills-evals · --min-rank1 95]
      PLAN -. advisory .-> BL4[block-ssot-check · report-only]
      PLAN -. advisory .-> BL5[block-context-health · report-only]
    end
    subgraph MAIN["main (push)"]
      BL1 & BL2 --> MAING[living-docs + gsd-pins callers]
      MAING --> TAGS["lib/<name>@<version> tags"]
    end
    subgraph CADENCE["Scheduled / at milestone close (GSD Path)"]
      WEEKLY[Weekly: repo-health sweep + skill drift] --> LD
      CLOSE[Milestone close: decision-review vs ADR horizon + GSD Path gate] --> LD
      EVAL[Eval changes: eval-integrity audit; rank-1 floor enforced] --> LD
    end
    LD --> LP[Living Docs: sole memory — ADRs, issues, research, architecture views]
```

Cadence map:

| Moment | Trigger | What runs | Authority |
|---|---|---|---|
| Session start | ritual step 5 (hooks/verify) | Living Docs context + `verify-gsd.sh` | gate-ish, local |
| Each task | user command (or GSD phase) | addyosmani phase skills, lazy | user |
| Pre-merge | PR | pr-gate blocks (changed-only) + `/ship` fan-out; high-stakes → 2-family review | merge = label opt-in only |
| Pre-merge (advisory) | PR touching docs/ | ssot-check report; context sizes report | advisory |
| Eval-harness changes | PR touching evals | eval-integrity audit; `--min-rank1 95` | verdict reported, not blocking |
| Milestone close | GSD Path gate | decision-review addendum on ADRs in horizon | record appended |
| Weekly | scheduled workflow | repo-health sweep; upstream skill drift (like upstream Skill Checks) | report |
| Per release | tag/PR | claim-check on published numbers (manual) | user |

**What makes it "automatic" and safe:** every automatic step is either (a) a
report, (b) a changed-only CI block keyed by pin sha256, or (c) a record
appended to the bundle. No automatic step edits code or docs; the only
automated merge remains the opt-in `automerge` label. The user (slash commands)
is the sole orchestrator; personas and audit skills never invoke each other.

## Troubleshoot logged

- Symptom: `gh repo view` printed `stars null` when querying `stargazers`
  directly; `stargazers_count` is the correct field. Cosmetic; noted so the
  next session doesn't chase a phantom null.
- Symptom: owner's tiering does not exist upstream; treating it as the
  owner's classification (not as a manifest claim) avoided inventing a
  provenance that isn't there.

## Implications

- ADR 0008 (Proposed) records the adoption; issue 0009 executes it, after
  ratification, stacked on issue 0008 (addyosmani adoption) or in parallel.
- `.agents/` gains at most two corpora roots (`agent-skills/`,
  `trust-skills/`), each under its own pin; Living Docs keeps `.agents/skills/`.
- No constitution amendment required: the pin discipline, one-memory rule and
  fail-open hooks already cover this; ADR 0008 narrows them by exception for
  `session-management` (rejected) and ssot-check (advisory-only).
- The harness design becomes the `## Orchestration` section of `AGENTS.md`
  when issue 0008/0009 land; this note is the design evidence, not the doc.

## Open Questions

- Ratify ADR 0008 (with or without the `session-management` rejection and the
  `code-review` high-stakes gating).
- Vendor root naming and pin format for the conorbronsdon corpus (no upstream
  tags exist; pin = commit SHA, same as GSD files carry `commit:` lines).
- Whether the weekly repo-health/drift workflow belongs in `pr-gate.yml`
  callers, a new cron workflow, or stays manual at first.

# References

[1] [conorbronsdon/agent-skills — repository](https://github.com/conorbronsdon/agent-skills). Available at: https://github.com/conorbronsdon/agent-skills. Accessed on: 2027-01-01.
[2] [conorbronsdon/agent-skills — README (skill table, install, other agents)](https://github.com/conorbronsdon/agent-skills/blob/main/README.md). Available at: https://github.com/conorbronsdon/agent-skills/blob/main/README.md. Accessed on: 2027-01-01.
[3] [conorbronsdon/agent-skills — .ssot.yaml (sha256-pinned adapted upstreams)](https://github.com/conorbronsdon/agent-skills/blob/main/.ssot.yaml). Available at: https://github.com/conorbronsdon/agent-skills/blob/main/.ssot.yaml. Accessed on: 2027-01-01.
[4] [conorbronsdon/agent-skills — Skill Checks workflow (tests + weekly drift)](https://github.com/conorbronsdon/agent-skills/blob/main/.github/workflows/skill-checks.yml). Available at: https://github.com/conorbronsdon/agent-skills/blob/main/.github/workflows/skill-checks.yml. Accessed on: 2027-01-01.
[5] [conorbronsdon/agent-skills — field-skills README (8 workflows, Python stdlib tools)](https://github.com/conorbronsdon/agent-skills/blob/main/field-skills/README.md). Available at: https://github.com/conorbronsdon/agent-skills/blob/main/field-skills/README.md. Accessed on: 2027-01-01.
[6] [conorbronsdon/agent-skills — ssot-check SKILL.md](https://github.com/conorbronsdon/agent-skills/blob/main/ssot-check/SKILL.md). Available at: https://github.com/conorbronsdon/agent-skills/blob/main/ssot-check/SKILL.md. Accessed on: 2027-01-01.
[7] [conorbronsdon/agent-skills — eval-integrity SKILL.md](https://github.com/conorbronsdon/agent-skills/blob/main/eval-integrity/SKILL.md). Available at: https://github.com/conorbronsdon/agent-skills/blob/main/eval-integrity/SKILL.md. Accessed on: 2027-01-01.
[8] [conorbronsdon/agent-skills — code-review SKILL.md (risk tiers, exact-commit receipt)](https://github.com/conorbronsdon/agent-skills/blob/main/code-review/SKILL.md). Available at: https://github.com/conorbronsdon/agent-skills/blob/main/code-review/SKILL.md. Accessed on: 2027-01-01.
[9] [conorbronsdon/agent-skills — decision-review SKILL.md](https://github.com/conorbronsdon/agent-skills/blob/main/field-skills/skills/decision-review/SKILL.md). Available at: https://github.com/conorbronsdon/agent-skills/blob/main/field-skills/skills/decision-review/SKILL.md. Accessed on: 2027-01-01.
[10] [conorbronsdon/agent-skills — context-health SKILL.md (budget presets)](https://github.com/conorbronsdon/agent-skills/blob/main/field-skills/skills/context-health/SKILL.md). Available at: https://github.com/conorbronsdon/agent-skills/blob/main/field-skills/skills/context-health/SKILL.md. Accessed on: 2027-01-01.
[11] [conorbronsdon/agent-skills — session-management SKILL.md (second-memory design)](https://github.com/conorbronsdon/agent-skills/blob/main/session-management/SKILL.md). Available at: https://github.com/conorbronsdon/agent-skills/blob/main/session-management/SKILL.md. Accessed on: 2027-01-01.
[12] [conorbronsdon/agent-skills — recover SKILL.md](https://github.com/conorbronsdon/agent-skills/blob/main/recover/SKILL.md). Available at: https://github.com/conorbronsdon/agent-skills/blob/main/recover/SKILL.md. Accessed on: 2027-01-01.

## Addendum (2027-01-01) — open cadence question resolved

The open question "should the weekly repo-health/drift loop be ratified?"
is resolved: the owner directed "fix all" (2027-01-01) and ADR 0008 carries
the decision-review addendum adopting `.github/workflows/weekly-health.yml`
(Mon 07:21 UTC, integrity + Tier-2 heartbeat + advisory reports; drift
opens one tracking issue). This note's cadence table is otherwise unchanged;
the loop is no longer manual/on-demand.

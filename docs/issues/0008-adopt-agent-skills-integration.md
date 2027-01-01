---
type: Issue
title: Adopt agent-skills integration (ADR 0007)
description: Execute the agent-skills adoption decided in ADR 0007 Proposed — pin, bootstrap, CI eval block, lazy-loading orchestration, and runtime smoke — without touching the tmp clone.
owner: arena-pattern maintainers
status: closed
labels: [agent-skills, orchestration, gsd, ci]
blocked_by: []
timestamp: 2027-01-01T00:00:00Z
---

# 0008. Adopt agent-skills integration (ADR 0007)

Implements [ADR 0007](../adr/0007-adopt-agent-skills-as-workflow-layer.md)
(currently Proposed — **do not start until ratified**). Evidence and criteria
in [research 0010](../research/0010-agent-skills-upstream-evaluation.md).

### Scope

- Included: (1) `.agents/agent-skills.version` pin (tag `0.6.22` + commit)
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

- A1: `.agents/agent-skills.version` exists, carries tag `0.6.22` and the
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

### Outcome (2027-01-01)

Implemented, with one acceptance item deliberately left open:

- **S1 done.** Pin `.agents/agent-skills.version` (`0.6.22`, commit
  `abeb209c43eb9fff62ab078d48c16d8d11d6257c`, source) + `scripts/bootstrap-agent-skills.sh`;
  vendored corpus `.agents/agent-skills/` = 258 files / ~1.0 MB. Idempotent:
  two consecutive re-vendors produce byte-identical trees
  (`find … | sort | xargs sha256sum | sha256sum` = `0d8ae1c…` both times).
  Excluded: upstream CI (`.github/`), `hooks/`, dev `docs/`, root meta
  (`AGENTS.md`/`CLAUDE.md`/`CONTRIBUTING.md`), `*-test.*`. Kept as inert data
  (needed for the upstream offline gate, never wired into host config):
  plugin manifests + `.claude/.gemini/.codex-plugin/.claude-plugin/.agents/plugins`
  command-parity dirs.
- **S2 done (wiring reviewed + YAML-linted; first green observed in CI pending).**
  `block-agent-skills-evals.yml` runs all six upstream validators + Tier-2
  evals (`--min-rank1 95`), offline and cacheless — the corpus is committed,
  so nothing is downloaded at gate time (deviation from the original
  sha256-cache wording, recorded in ADR 0007). Wired as `pr-gate`
  `agent_skills` leg (verdict-affecting) and push-main caller `agent-skills.yml`.
  Local run from the vendored tree: validators 6/6 PASS; evals 172/172 PASS,
  rank-1 100% (114/114), wall clock 0.08s; Wilson LB 0.9674 ≥ 0.95.
- **S3 done.** `AGENTS.md` `## Orchestration — layer boundaries (ADRs 0007/0008)`
  added (three layers, lazy loading, `/ship` fan-out-only persona rule,
  high-stakes = trust-skills code-review). CLAUDE.md symlink intact.
- **S4 partial — A6 residual.** No agent-harness runtime exists in this
  sandbox (`command -v claude` empty; Node present). The deterministic half
  of the smoke ran (all validators + Tier-2 EXECUTE the vendored skills'
  routing corpus). The interactive `/agent-skills:spec→plan→build→test→review`
  activation remains for a real harness — tracked together with issue
  0003-class outside-sandbox verification; evidence to be pasted here then.

Acceptance: A1 ✅ · A2 ✅-wiring (CI observation pending) · A3 ✅ · A4 ✅ (fallback
checker; `living-docs check` binary pending, issue 0003) · A5 ✅ (`git ls-files | grep ^tmp/` = 0; exclude line 9 holds)
· A6 ⏳ residual · A7 ✅ (rollback = delete pin + drop block call + `git rm -r .agents/agent-skills`
+ revert AGENTS.md section — restores pre-change state; documented, not destructively executed).

### Troubleshoot log

- Bootstrap test-exclusion regex silently kept 13 `*-test.js`: `find -regex`
  is whole-path Emacs regex; groups need `\(\)` and alternation `\|`.
  Fixed with `-regextype posix-extended`; corpus re-vendored; 0 test files remain.
- Upstream tag is bare `0.6.22` (no `v`): first-pass docs assumed `v0.6.22`
  (404 on `releases/tag/v0.6.22`). Records corrected; pin carries `0.6.22`.
- `validate-versions`/`validate-commands` initially failed on missing
  plugin manifests and `.claude`/`.gemini` command parity dirs — fixed by
  vendoring those as inert data (see S1); all six validators now PASS.
- Cacheless block: ADR 0006's sha-keyed cache fits downloaded artifacts;
  in-repo vendored corpus has no download, so the block re-verifies content
  directly every run. Deviation recorded in ADR 0007 (Decision §5).

(The `tmp/agent-skills/` clone is disposable: `.git/` removed, `tmp/`
excluded from tracking; adoption re-fetches from the pin.)

### Update (2027-01-01, second pass — owner directive "fix all")

- **A2 observed green in CI.** PR #10 (run 53198556746, merge commit
  `6dc661b`): `living-docs` block PASS (11s), `gsd-pins` block PASS (29s,
  incl. Atlas `lang list` and native Browser), `agent-skills` block PASS
  (validators + Tier-2 172/172), `gate` PASS. The new blocks are no longer
  unobserved.
- **A6 completed** via the GSD-equivalent sequence with the vendored
  skills actually activated — explicitly **not** inside a provider-backed
  `gsd` session (this environment has no model API key; `gsd --print ping`
  fails cleanly with `No API key found for the selected model`):
  - Scratch task (`wcount`, Python stdlib CLI) in `/tmp/smoke-a6` (fresh
    git repo, never part of this repository).
  - `spec-driven-development`: `spec.md` (Phase 0 skipped — single
    capability; acceptance criteria as contract). `planning-and-task-breakdown`:
    `plan.md` (TDD slices).
  - `test-driven-development`: RED = 7 failing tests (module absent) →
    GREEN = 9/9 `unittest` pass. Fixed during the loop: spec char-count
    constants (arithmetic slip in expectations), `unittest.mock` import.
  - `code-review` (trust-skills; risk tier **Code** → independent reviewer
    required, lens adversarial): no second model family exists in this
    environment — review executed same-family and reported as such, **no
    independent sign-off claimed**. Adversarial lens found 2 real bugs,
    both fixed with regression tests: (1) literal `<stdin>` path collided
    with the stdin sentinel (now a sentinel object), (2) totals line
    printed zeros when every input failed (now suppressed; exit 2).
    `chars` unit ambiguity pinned in the spec (code points, R8).
  - Receipt: `spec.md`/`plan.md`/`wcount.py`/`test_wcount.py` at HEAD
    `af0e557`; history `72df8cf → 8aeec45 → af0e557`;
    `python3 -m unittest` → OK (9 tests).
- **Verdict.** A6 satisfied per its letter (GSD-equivalent sequence, skills
  activated, evidence here), with the residual delta stated: a live
  provider-backed `gsd auto` receipt (2-minute check on any machine with a
  model key) remains environment-bound. Closed on that basis; reopen if the
  owner requires the live-`gsd` variant.
- Rollback path re-verified conceptually (A7): delete
  `.github/workflows/weekly-health.yml` alongside the earlier rollback
  steps restores the pre-change state.

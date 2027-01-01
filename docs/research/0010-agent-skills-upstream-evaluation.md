---
type: Research
title: addyosmani/agent-skills upstream evaluation
description: Evidence-backed evaluation of addyosmani/agent-skills 0.6.22 — what it ships, how it was verified offline, how it composes with the GSD stack and Living Docs, and the risks and costs of adopting it.
status: Accepted
tags: [agent-skills, evaluation, orchestration, upstream]
timestamp: 2027-01-01T00:00:00Z
---

# 0010. addyosmani/agent-skills upstream evaluation

## Question

Can `addyosmani/agent-skills` be used as the engineering-workflow layer of
this template — on top of the GSD execution stack and the Living Docs memory
— and if so, how, at what cost, and with which risks? Feeds
[ADR 0007](../adr/0007-adopt-agent-skills-as-workflow-layer.md) and
[issue 0008](../issues/0008-adopt-agent-skills-integration.md).

## Method

On 2027-01-01, in this environment: cloned the upstream repository
`--depth 1` (tag `0.6.22`, HEAD `2026-12-30` push) into `tmp/agent-skills/`
— **isolated, never committed**: its `.git/` was removed and `tmp/` is
excluded via `.git/info/exclude` (local-only, not tracked), so `git status`
stays clean and no part of the clone can be pushed. The evaluation counted
274 derived artifacts, parsed every manifest, and **executed the upstream's
own deterministic gates** rather than trusting prose:

- `node scripts/run-evals.js` (upstream Tier-2 evals): **172/172 checks
  passed, 0 errors, 0 warnings; trigger rank-1 rate 100% (114/114 positive
  prompts)**.
- All upstream validators: `validate-skills.js` (26 skills + 5 personas,
  0 errors), `validate-commands.js` (10 commands), `validate-plugin-manifest.js`,
  `validate-versions.js` (all manifests at 0.6.22), `validate-artifact-paths.js`,
  `validate-reference-links.js` — all PASSED.
- Eval corpus measured: 26 case files, 114 positive + 58 negative prompts,
  45 behavioral evals, 70 fixtures — every skill ships an eval case, which
  keeps the routing signal comparable across the catalog.
- Install channels for the *template's own* binary (`living-docs`) probed as
  a control: npm registry reachable (`npm view @ejklock/living-docs@0.43.0`
  OK, local `npm pack` OK, shim code read — it downloads the GitHub release
  asset and verifies sha256), GitHub API and `github.com` git clone reachable,
  but **`objects.githubusercontent.com` (release assets) hard-fails with
  `SSL_ERROR_SYSCALL`**; `cargo` absent. So binary bootstrap channels 1 and 2
  are both egress-blocked here; channel 3 unavailable — see Troubleshoot.
- Environment plugins probed: filesystem/env scan for agent-harness plugins
  found **none locally** (no `~/.claude`, no `~/.agents`, no related env vars);
  the platform-connected apps (Linear, Notion, Google Drive/Docs, Supabase,
  Vercel) contain **no record** mentioning this repo or `agent-skills`
  (Linear issue search, Notion search, Drive full-text search — all empty or
  unrelated). The only live agent-environment assets remain the vendored
  pins in `.agents/` and the GSD/Living Docs toolchain.
- Upstream identity verified via GitHub API: MIT license, sole maintainer
  attribution (Addy Osmani), primary language JavaScript, ~128k stars,
  created 2026-02, actively pushed (2026-12-30). Manifests are consistent
  (`plugin.json`, `.claude-plugin/marketplace.json`, `.codex-plugin/plugin.json`,
  `.agents/plugins/marketplace.json`) and pass the upstream's own schema/version
  validators.

## Findings

| Area | Finding | Evidence | Confidence |
|---|---|---|---|
| Scope | 26 skills cover the full lifecycle DEFINE→PLAN→BUILD→VERIFY→REVIEW→SHIP; 5 personas (`code-reviewer`, `security-auditor`, `test-engineer`, `accessibility-auditor`, `web-performance-auditor`); 10 user-invoked commands; 8 shared reference checklists. This is the **process-content** layer the template lacks — Living Docs owns memory, GSD owns workflow state/execution; neither ships senior-engineering workflow content. | `skills/` (26 dirs, 7,597 SKILL.md lines), `agents/`, `.claude/commands/`, `references/` | high |
| Quality gates | Upstream ships a deterministic, in-repo eval harness (Tier 2) that runs clean offline: rank-1 routing 100%, zero description collisions. Tier 3 (behavioral traces via `claude` CLI) is opt-in and spends tokens — correctly kept out of CI. | `scripts/run-evals.js` run above; `evals/README.md` | high |
| Orchestration model | The user/slash command is the orchestrator; **personas never invoke personas**; only endorsed multi-persona pattern is parallel fan-out with a single merge (`/ship`: code-reviewer + security-auditor + test-engineer); sequential user-driven pipeline `/spec→/plan→/build→/test→/review→/ship`; research isolation via `Explore`. Matches this template's GSD philosophy (user-in-the-loop milestone gates) instead of fighting it. | `references/orchestration-patterns.md`; `commands/ship.md`; `AGENTS.md` upstream | high |
| Runtime fit | Works with any Markdown-consuming agent; plugin manifests target Claude Code, Codex, and a generic `.agents` marketplace; no hard dependency on a single harness. Hooks (`hooks/session-start.sh`) inject the meta-skill but are deliberately *not* wired by the plugin (would duplicate native routing) — must not be double-wired here either. | upstream `plugin.json`, `.codex-plugin/plugin.json`, `hooks/session-start.sh`; `docs/getting-started.md` | high |
| Overlap risk | Conceptual overlap with GSD Core (phase loop) and with Living Docs (`documentation-and-adrs` vs ADR discipline) exists but is non-destructive: GSD provides *execution governance* (Atlas→Path→Core→Pi→Browser), Living Docs provides *decision memory*, agent-skills provides *what to do inside each phase*. The ADR skill explicitly defers to existing conventions ("match the existing convention first") — it will follow `docs/adr/` and the CLI-owned indexes instead of inventing `docs/decisions/`. | `skills/documentation-and-adrs/SKILL.md` §"Match the existing convention first"; `docs/architecture/gsd-stack.md` | high |
| License | MIT, copyright Addy Osmani — vendoring with license retention is compatible with this template's existing pin-and-vendor governance (same class as the Living Docs corpus). | `LICENSE`; upstream manifests | high |
| Trust/supply chain | Star count is not a substitute for verification; here verification is real (gates executed locally, 2027-01-01). Remaining residuals: Tier-3 behavioral evals not run (needs `claude` CLI + tokens); no sandboxed execution of the upstream's own CI; upstream has a single active maintainer → pin discipline is mandatory. | `gh repo view`; local runs above | high |
| Egress | This environment cannot fetch GitHub release assets (`objects.githubusercontent.com` fails) but can fetch `github.com` git and npm metadata — the same class of constraint already documented for the Living Docs binary. Vendoring by **git clone of the pinned tag** is the only reliable install path here. | curl probes above; `scripts/bootstrap-living-docs.sh` channel analysis; [issue 0003](../issues/0003-pending-outside-sandbox-verifications-for-pinned-binaries.md) | high |
| Persistence | The evaluated clone is intentionally disposable (`tmp/`, gitignored locally, `.git/` removed). Adoption must re-fetch the pinned tag through the same bootstrap pattern used for Living Docs/GSD — never by copying the tmp tree wholesale into git. | §Method; `scripts/bootstrap-living-docs.sh` design | high |

## Judgment (critérios, prós/contras, riscos, decisão recomendada)

Criteria, weighed for *this* template:

1. **Fills a real gap** — yes: GSD+Living Docs govern *that* and *why*; they do
   not ship *how*. agent-skills is the missing how. (Met)
2. **Governed by the existing pin discipline** — yes, if vendored exactly like
   `.agents/skills/` with a single pin (`.agents/agent-skills.version`) and a
   sha-verified bootstrap. (Met, with design constraints in ADR 0007)
3. **Deterministically verifiable in CI** — yes: Tier-2 evals + validators run
   offline in seconds; natural fit as a new lego block in `pr-gate.yml`
   (`block-agent-skills-evals`) keyed by the pin sha256. (Met)
4. **No duplication of memory or authority** — yes, if skills defer to
   Living Docs records and GSD keeps execution authority; the upstream ADR
   skill already matches-on-convention instead of imposing one. (Met)
5. **Licensing attribution** — MIT; keep upstream `LICENSE` and copyright in
   the vendored tree. (Met)
6. **Context economy** — 7,597 lines across 26 skills is *not* context-free;
   must be loaded lazily (never all at once), routing through the meta-skill or
   host-native activation. (Risk — mitigations in ADR 0007)
7. **Maintenance** — new pin to bump; upstream moves fast (~weekly);
   `--min-rank1 95` ratchet should be recorded as the acceptance floor.
   (Risk — accepted, same class as five GSD pins already governed)

Pros: full lifecycle coverage with rebutted anti-rationalizations and red
flags; deterministic proof the catalog routes correctly; personas endorsed
only in a single parallel-fanout merge (compatible with GSD); MIT; mature
multi-harness manifests; strong install/docs; actively maintained.

Contras / not adopted unchanged: (i) the tmp clone must not become the
install; (ii) `/build auto` removes only inter-task human stepping — it must
not bypass GSD milestone gates or the Living Docs gate; (iii) upstream
`hooks/session-start.sh` must stay unwired here (would double-route with GSD
Core's own routing); (iv) Tier-3 evals are token-burning and stay opt-in;
(v) `docs/decisions/` default in the upstream ADR template is **overridden**
by this repo's `docs/adr/` convention (the skill itself says so); (vi) upstream
AGENTS.md/CLAUDE.md must **not** be copied into this repo's root — only the
skills/agents/commands corpora are vendored, exactly as Living Docs did.

Risks and validation: pin drift → sha-keyed CI block re-verified against the
pin on restore; double routing → keep one router per host (GSD Core in
Claude Code; host-native activation elsewhere) and never wire the upstream
hook; context bloat → load skills on demand, never wholesale; persona abuse →
enforce fan-out-only merging in review discipline; silent eval regression →
`--min-rank1 95` gate on every PR touching the pin. Decision recorded in
[ADR 0007](../adr/0007-adopt-agent-skills-as-workflow-layer.md) (Proposed).

## Troubleshoot logged

- Symptom: `curl` to the living-docs release-asset host fails with
  `SSL_ERROR_SYSCALL` while `github.com` and `registry.npmjs.org` both work;
  `npm view` and `npm pack` succeed, but the npm shim itself downloads from
  the same blocked host, and `cargo` is absent. Consequence: binary bootstrap
  channels 1 and 2 are both egress-dead in this sandbox; only the advisory
  fallback checker and a git-clone vendoring path remain. This is the same
  egress class already tracked in [issue 0003](../issues/0003-pending-outside-sandbox-verifications-for-pinned-binaries.md);
  the adoption plan therefore re-vendors from the pinned **git tag**, not the
  release asset.
- Symptom: upstream's session-start hook requires `jq` and would inject the
  meta-skill a second time on hosts that route skills natively. Consequence:
  the integration must not wire that hook; it stays available for hosts
  without native routing only. Do not copy upstream `AGENTS.md`/`CLAUDE.md`.
- Symptom: the tag and release are named `0.6.22` — bare, without the `v`
  prefix assumed in the first pass (`git ls-remote --tags` shows `0.6.22`;
  the GitHub release API confirms tag `0.6.22`, published 2026-12-30;
  `releases/tag/v0.6.22` is a 404). Consequence: references corrected in
  the same change; the pin and the bootstrap carry the bare `0.6.22`.

## Implications

- One new pin (`.agents/agent-skills.version`: tag + commit, mirroring the
  GSD pin format) and one new bootstrap script; CI gains a
  `block-agent-skills-evals` lego block and the pr-gate plan gains the
  `agent_skills` matrix leg; the tree stays otherwise unchanged.
- The orchestration becomes three-layered and non-overlapping: Living Docs
  (memory/gate) → GSD (execution governance) → agent-skills (phase content),
  with the user's slash commands as the only orchestrator and personas limited
  to the parallel fan-out + merge pattern.
- Green runs on `main` keep rebuilding the eval block cache just like the
  `living-docs` and `gsd-pins` blocks (ADR 0006), so reuse never bypasses
  the pin.
- No amendment to the constitution is required: the pin discipline and
  one-memory rules already cover this; ADR 0007 (Proposed) records the
  choice, issue 0008 tracks the execution.

## Open Questions

- Ratify ADR 0007 (or reject it); nothing ships until then.
- Whether the first adoption re-vendors *all* 26 skills or a phased subset
  (recommendation: all — partial catalogs break the rank-1 eval contract).
- Node >= 24 for the upstream CI-equivalent gate locally (sandbox has v22;
  CI runs Node 24 — fine, same as GSD blocks).

# References

[1] [addyosmani/agent-skills — repository](https://github.com/addyosmani/agent-skills). Available at: https://github.com/addyosmani/agent-skills. Accessed on: 2027-01-01.
[2] [addyosmani/agent-skills — pinned tag 0.6.22](https://github.com/addyosmani/agent-skills/releases/tag/0.6.22). Available at: https://github.com/addyosmani/agent-skills/releases/tag/0.6.22. Accessed on: 2027-01-01.
[3] [agent-skills — skill catalog and commands (README)](https://github.com/addyosmani/agent-skills#commands). Available at: https://github.com/addyosmani/agent-skills#commands. Accessed on: 2027-01-01.
[4] [agent-skills — orchestration patterns reference](https://github.com/addyosmani/agent-skills/blob/main/references/orchestration-patterns.md). Available at: https://github.com/addyosmani/agent-skills/blob/main/references/orchestration-patterns.md. Accessed on: 2027-01-01.
[5] [agent-skills — evals README (Tier 1/2/3)](https://github.com/addyosmani/agent-skills/blob/main/evals/README.md). Available at: https://github.com/addyosmani/agent-skills/blob/main/evals/README.md. Accessed on: 2027-01-01.
[6] [agent-skills — adoption guide (greenfield/brownfield)](https://github.com/addyosmani/agent-skills/blob/main/docs/adoption-guide.md). Available at: https://github.com/addyosmani/agent-skills/blob/main/docs/adoption-guide.md. Accessed on: 2027-01-01.
[7] [agent-skills — skill anatomy and authoring contract](https://github.com/addyosmani/agent-skills/blob/main/docs/skill-anatomy.md). Available at: https://github.com/addyosmani/agent-skills/blob/main/docs/skill-anatomy.md. Accessed on: 2027-01-01.
[8] [agent-skills — comparison with Superpowers and Matt Pocock's skills](https://github.com/addyosmani/agent-skills/blob/main/docs/comparison.md). Available at: https://github.com/addyosmani/agent-skills/blob/main/docs/comparison.md. Accessed on: 2027-01-01.
[9] [skills CLI — npx skills add](https://github.com/vercel-labs/skills). Available at: https://github.com/vercel-labs/skills. Accessed on: 2027-01-01.

## Addendum (2027-01-01) — eval-integrity audit of the Tier-2 gate evidence

Single-auditor pass over this note's "Tier-2: 172/172, rank-1 100%" claim,
using the `eval-integrity` rubric (trust-skills corpus,
[ADR 0008](../adr/0008-adopt-proportionate-review-skills.md)); no subagents
(small surface, one scoring file). Evidence from the vendored `0.6.22`
corpus at `.agents/agent-skills/` and today's re-run.

| Dimension | Rating | Evidence |
|---|---|---|
| Pre-registration | PARTIAL | Cases are committed with the skills they test (`evals/cases/<name>.json`, "Every skill ships with an eval file" — `.agents/agent-skills/evals/README.md:191`; tag 0.6.22). Temporal ordering cannot be proven from a depth-1 clone; no separate pre-registration artifact exists. |
| Contamination | PARTIAL (N/A for Tier 2) | Tier 2 is lexical TF-IDF, not a model (`evals/README.md:27-31`, `scripts/run-evals.js:6-19`) — prompt memorization is not a failure mode there. Tier 3 (behavioral, stochastic) remains contaminable-in-principle; unauditable here → treated as UNVERIFIED below. |
| Holdout hygiene | PARTIAL | No holdout prompt set is published or withheld; the suite is public. For a CI regression gate this is acceptable by design (not a benchmark), not acceptable as model-quality proof. |
| Judge validity | PRESENT (Tier 2) / UNVERIFIED (Tier 3) | No judge in Tier 2 — deterministic ranker (`scripts/run-evals.js:6-19`, re-run today: exit 0, 172/172, rank-1 100% 114/114). Tier 3 uses an `llm` grader with documented run-to-run variance (5/7, 2/7 fire rates, `evals/README.md:129`) — never run here, never in CI by upstream design. |
| Statistical honesty | PARTIAL (+ ad-hoc bound) | Upstream reports point estimates, no CIs anywhere in tooling or docs. Ad hoc here: with n=114 rank-1 positives, 114/114 passes, Wilson one-sided 95% lower bound = **0.9674** — the 95% floor survives sampling uncertainty; `--min-rank1 95` is therefore a sound gate, not a lucky draw. Aggregation is binary per-case; pass@k/pass^k not applicable (deterministic). |
| Reproducibility | PRESENT | Deterministic suite, no network, no model calls; pinned tag 0.6.22 (commit `abeb209c…`) vendored at `.agents/agent-skills/`; identical result from the isolated clone (research 0010 body) and from the vendored tree today (0m0.08s wall). Environment: Node v22.22.3 (local) — block pins `node-version: '22'`. |
| Leaderboard exclusions & publish mechanics | PRESENT (by absence) | Upstream publishes no leaderboard and no public aggregate; the gate result is local CI evidence for this template, nothing more is claimed. docs/ never advertises a score. |

**VERDICT: VALID AS ADOPTION GATE — NOT BENCHMARK EVIDENCE.** The claim
"Tier-2 passes at 0.6.22" is real, deterministic, reproducible offline and
statistically floor-safe (0.9674 > 0.95). It says nothing about behavioral
skill quality; Tier-3 evidence remains absent and stays opt-in (tokens,
stochastic). Any future PR that restates Tier-2 as model-quality evidence
should be rejected under this note. Next re-audit: when the corpus pin next
bumps (claim re-verified on the new pin) or if `--min-rank1` is lowered.

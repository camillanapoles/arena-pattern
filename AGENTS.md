# AGENTS.md — arena-pattern hard rules

Read this first, every session. (`CLAUDE.md` is a symlink to this file.)

## Session start ritual

1. Read `docs/constitution.md` — the root of trace: scope and non-negotiables.
2. If the `living-docs` CLI is installed, run `living-docs read records`
   (active records only) — never `index.md` directly as a substitute for the
   compiled view. Without the CLI, read `docs/index.md` and the records on
   your topic.
3. Before editing or retiring a record, check who depends on it:
   `living-docs read records --links-to <TYPE/NNNN>` and `--impact <TYPE/NNNN>`.
   Before editing a code file: `living-docs read records --cites <PATH>`.
4. Load the skill for your task from `.agents/skills/` (below) *before*
   authoring anything — the stub routes, `rules/` + `templates/` instruct.
5. Arm and verify the environment before relying on any tool — confirm
   `git config core.hooksPath` prints `.githooks` (else run
   `scripts/bootstrap-living-docs.sh`), then run `scripts/verify-gsd.sh`
   for the pin-vs-installed matrix; MISSING tools install on demand via
   the bootstraps, a MISMATCH means stop and re-bootstrap at the pin.

## Living Docs

Living Docs is a **decision log with a gate**. It records the engineering
decisions a future reader would pay to rediscover, and refuses to let a
record exist unindexed, untyped, or silently rewritten. It is not per-layer
paperwork.

> Write an **ADR** when a future reader would pay to rediscover *why* you
> chose this over the alternatives — i.e. the decision is expensive to
> reverse. Otherwise put the choice in the active issue's Decision section,
> the moment you make it. When in doubt, it is an issue, not an ADR.

The spine: **every piece of knowledge has exactly one home, that home is
indexed, and a material decision ships with its record.**

### Memory mandate — record it where it belongs, same change

Knowledge left only in chat does not exist. Each kind has one home (full map:
`docs/context/glossary.md`):

| Knowledge | Home |
|---|---|
| Memory (what governs now) | The `docs/` trail: constitution → PRD (optional) → ADR → issues → code |
| Method (reproducible how) | Issue Plan / research Method — versions, tools, proof commands |
| Insight (choice + why) | Issue Decision section, or ADR when expensive to reverse |
| Troubleshoot (failure diagnosed) | Research Findings row linked from the issue/ADR it unblocked |
| Anti-pattern (named failure) | ADR Rejected alternatives + constitution Non-negotiables |

### Locations

| Artifact | Location |
|---|---|
| Constitution | `docs/constitution.md` |
| ADRs | `docs/adr/NNNN-slug.md` |
| Issues | `docs/issues/NNNN-slug.md` |
| Research | `docs/research/NNNN-slug.md` (+ `references.md` roll-up) |
| Architecture views | `docs/architecture/` (Mermaid) |
| Context / glossary | `docs/context/` |
| Skills (canonical) | `.agents/skills/` — **plural** (see ADR 0001) |
| Version pin (single home) | `.agents/living-docs.version` |
| Hooks in force | `.living-docs/hooks/`, `.githooks/pre-commit`, `.claude/settings.json` |

## Skills — load before authoring

Installed vendored at the pinned tag in `.agents/living-docs.version`
(upstream: https://github.com/ejklock/living-docs-skill). With the CLI binary
installed, prefer `living-docs read guide <topic>`; the vendored `rules/` and
`templates/` on disk are the identical embedded corpus.

- `living-docs` — the discipline: `.agents/skills/living-docs/SKILL.md`
  (invariants, doc trail, per-type rules under `rules/`, templates under
  `templates/`).
- `okf-knowledge-format` — frontmatter/index format of every record:
  `.agents/skills/okf-knowledge-format/SKILL.md`.
- `research-artifacts` — research notes and source discipline:
  `.agents/skills/research-artifacts/SKILL.md`.
- `living-docs-drift` — advisory doc-to-code drift reports:
  `.agents/skills/living-docs-drift/SKILL.md`.

## GSD (execution workflow)

Five pinned tools — pins `.agents/gsd-{core,pi,path,atlas,browser}.version`,
installed by `scripts/bootstrap-gsd.sh` (`--dry-run` first; ADR 0003/0004):

- **GSD Core** — phase-loop framework installed into your runtime by its
  official installer (default project-local Claude Code; repeat
  `--core-runtime`). Never copy its source agents/commands raw.
- **GSD Pi** — standalone agent binary (`gsd`); database-authoritative state.
- **GSD Path** — disk-backed gated pipeline; official installer writes its
  host skills project-locally (default Claude). State is resumable scratch.
- **GSD Atlas** — alpha codebase map (CLI + MCP + Skill); `init` registers
  user-scope, indexing (`build`) needs Node >= 24.16. Derived index only.
- **GSD Browser** — native CDP automation binary; npm postinstall fetches
  it (sha256-verified). Wrapper-only installs do nothing — see ADR 0004.

Boundary: this bundle is the decision memory; GSD owns execution workflow
state only (generated, gitignored). One authority per state directory —
modeled markdown under GSD Core alone, the database under GSD Pi. Commit
before switching tools; use the sync/doctor/migrate bridges.

Continuous-use rules (ADR 0005) — every activity, in sequence:

1. Orient with Atlas before touching code (map/impact, ADR-cited); if it
   is unavailable, record why in the issue.
2. Milestone-shaped work goes through Path gates; skip only with a
   recorded reason.
3. Execute in Core by default; Pi for standalone/review sessions. Commit
   before switching tools — one authority per state directory.
4. UI-affecting changes need Browser evidence (screenshot/flow)
   referenced in the issue.
5. Run `scripts/verify-gsd.sh` before relying on GSD tools; a MISMATCH
   means stop and re-bootstrap at the pin.
6. Generated GSD state is never committed: `main` stays the clean
   replication pattern; installs are on demand from the pins.
7. Durable decisions and evidence land in `docs/` via the Living Docs
   ritual — never only inside tool state.

PR automation (ADR 0006): PRs run the `pr-gate` — a changed-only plan
selects the living-docs / gsd-pins lego blocks, sha256-keyed caches reuse
blocks from green `main` (always re-verified against pins), and one
updated-in-place comment carries the verdict. Never bypass the gate;
merge happens automatically only with the per-PR `automerge` label.
Bump a pin → move its `lib/<name>@<version>` tag in the same change.

## Orchestration — layer boundaries (ADRs 0007/0008)

The automatic workflow harness (diagram: `docs/architecture/orchestration.md`).
Three layers, one owner each; **no layer routes another** — the user (slash
command or GSD phase) is the only orchestrator:

1. **Living Docs** — sole memory & record gate (`docs/`). Decisions and
   evidence land here or they do not exist.
2. **GSD** — execution state and continuous-use rules (above).
3. **agent-skills corpora** — phase content and audits only, vendored +
   pinned, never edited in place, loaded lazily (1–2 per task):
   - `.agents/agent-skills/` (pin `0.6.22`, ADR 0007) — lifecycle skills,
     commands, personas. Personas fan out only inside `/ship` (routine code)
     and merge into one verdict; for **high-stakes** changes (auth, CI,
     dependencies, deploy, publish) use `.agents/trust-skills/code-review`
     instead: exact-commit packet, two independent reviewers from different
     model families + lenses, receipt bound to HEAD.
   - `.agents/trust-skills/` (pin `da16959…`, ADR 0008) — proportionate-
     review audits, advisory-only, reports/records only, never blocks,
     never self-invokes: `decision-review` (milestone close — review every
     Accepted ADR whose horizon elapsed), `eval-integrity` (any PR with an
     eval claim), `ssot-check` (value-copy drift, report-only),
     `repo-health` + `context-health` (periodic), `claim-check` /
     `recover` / `skill-creator` (on demand).
4. **Refresh corpora only via their bootstraps**
   (`scripts/bootstrap-agent-skills.sh`, `scripts/bootstrap-trust-skills.sh`);
   bump the pin in the same change. Upstream hooks/root AGENTS.md stay
   unwired; upstream `session-management` is rejected — cross-session
   memory lives in Living Docs + GSD Pi, never in a parallel `state/` home.

## Hard rules

1. **Docs-first for material decisions.** An expensive-to-reverse choice
   ships its ADR in the same change. A routine change needs no new record.
2. **You write only the body below the closing `---`** of a record.
   Frontmatter and index rows are CLI-owned (`living-docs write new/set`,
   `manage index`/`fmt`). Hand-written indexes fail `check`; run
   `living-docs manage index` to repair/normalise.
3. **Edit in place, retire with Deprecated, never delete.** Accepted ADRs are
   living records; version control keeps history.
4. **No structural change without its doc** — update the record *and* its
   Mermaid diagram in the same change. Diagrams are always Mermaid.
5. **Issues local-first.** Draft in `docs/issues/` first; the repo file is
   the trace, any tracker is a mirror.
6. **Pin discipline.** Never track upstream `main`; never commit the
   `living-docs` binary; never edit `.agents/skills/` in place (refresh from
   the pin via `scripts/bootstrap-living-docs.sh --refresh-skills`).
7. **Hooks.** The pre-commit doc-gate is fail-open without the binary and
   hard in CI (ADR 0002). Never bypass with `--no-verify` as a routine.
8. **Bootstrap.** Run `scripts/bootstrap-living-docs.sh` in a fresh clone;
   `--dry-run` prints the plan. It installs the pinned binary when possible,
   materialises hooks, arms `core.hooksPath`, and verifies the bundle
   (real `living-docs check`, else the advisory fallback checker).
9. **Artifacts in English** — code, docs, commits. Conversation follows the
   user's language.

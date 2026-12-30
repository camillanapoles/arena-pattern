# arena-pattern

A reusable **template for agentic development environments** — `gsd` + GitHub
workflow lineage, governed by Living Docs. Clone it and a new project
immediately inherits: agent skills, governance hooks, a living decision log
(`docs/`), a pinned bootstrap, fallback validation, and a CI gate. The
template itself is stack-agnostic; it governs *how* work and decisions are
recorded, never what technology a project uses.

## Quickstart

```bash
git clone <this-repo> my-project && cd my-project

# 1. Bootstrap: install the pinned living-docs binary (when the network
#    allows), materialise hooks, arm the doc-gate, verify the bundle.
#    --dry-run prints the full plan without changing anything.
scripts/bootstrap-living-docs.sh --dry-run
scripts/bootstrap-living-docs.sh

# 2. Read the rules every agent session starts from:
cat AGENTS.md            # hard rules + session ritual
cat docs/constitution.md # scope + non-negotiables (root of trace)
```

Without the binary (restricted environments), steps still work: the skills
are readable on disk under `.agents/skills/`, the pre-commit gate skips with
a notice locally, the advisory fallback checker validates the bundle, and CI
runs the full gate. See `docs/adr/0002-…` for why.

## Replicate into another project

The canonical method is recorded once — in
[`docs/adr/0001-adopt-living-docs-under-agents-skills.md`](docs/adr/0001-adopt-living-docs-under-agents-skills.md)
(evidence: `docs/research/0001-…`). In short:

1. Copy this tree (or start from it as your template repo).
2. Keep the pin single-homed in `.agents/living-docs.version`; bump it only
   by editing that file, then run `scripts/bootstrap-living-docs.sh --refresh-skills`
   to re-vendor `.agents/skills/` from the new tag.
3. Run `scripts/bootstrap-living-docs.sh` (Living Docs binary + hooks) and
   `scripts/bootstrap-gsd.sh` (all five pinned GSD tools):
   materialise hooks, and verify — expect `living-docs check docs` green
   (first binary run may normalise indexes via `living-docs manage index`;
   review the diff).
4. Replace the constitution's scope with your project's (by amendment) and
   open your first issue in `docs/issues/` — local-first, always.

Placement note: `.agents/skills/` is **plural** — the cross-harness skills
convention; no harness uses a singular `.agent/`. Harness-native installs
(`.claude/skills`, `.codex/skills`, …) are derived placements from the CLI,
never a second canonical copy.

## What's in the box

| Path | What it is |
|---|---|
| `AGENTS.md` (+ `CLAUDE.md` symlink) | Hard rules + session-start ritual for any agent |
| `.agents/skills/` | Vendored Living Docs corpus (4 skills: rules + templates), pinned |
| `.agents/gsd-{core,pi,path,atlas,browser}.version` | Single-home pins for the five GSD tools (same discipline) |
| `.agents/living-docs.version` | Single home of the upstream pin |
| `.living-docs/hooks/`, `.githooks/pre-commit`, `.claude/settings.json` | Session teaching + pre-commit doc-gate, as upstream installs them |
| `docs/` | Living bundle: constitution, ADRs, issues, research, context, Mermaid views — the project's memory (method, insight, troubleshoot, anti-patterns each have a designated home: `docs/context/glossary.md`) |
| `scripts/bootstrap-living-docs.sh` | Idempotent install/refresh/verify from the pin |
| `scripts/bootstrap-gsd.sh` | Installs the five pinned GSD tools (Core/Path official installers, Pi/Atlas/Browser npm); generated trees gitignored |
| `scripts/check-bundle-fallback.py` | Advisory subset checker for binary-less environments (never the authority) |
| `.github/workflows/living-docs.yml` | Hard gate: installs the pin, runs `living-docs check docs` |

## Status

Template Phase 1 is bootstrapped and recorded in
`docs/issues/0001-bootstrap-agentic-template-with-living-docs.md` (done).
Known environment quirk, recorded in `docs/research/0001-…`: in the Arena
sandbox the upstream release-asset host is unreachable, so the binary could
not be installed there; the bootstrap's three channels (release asset → npm
→ Cargo) cover normal machines, and CI always gates. GSD Core and GSD Pi
are adopted pinned the same way (ADR 0003; installs proven in the sandbox,
residual dev-machine verifications tracked in the pending-verifications
issue), and GSD Path, GSD Atlas (alpha), and GSD Browser join them the
same way (ADR 0004; Path + Atlas init proven in the sandbox, Browser's
native binary proven in CI). Atlas indexing needs Node >= 24.16.

## GSD library: install and use (continuous)

The five pinned GSD tools form one sequential stack (ADR 0005; flow in
`docs/architecture/gsd-stack.md`): **Atlas** orients (cited codebase map),
**Path** governs gated milestones, **Core** executes by default, **Pi**
runs standalone sessions, **Browser** verifies UI-affecting work — and
the Living Docs bundle in `docs/` closes every loop as the sole decision
memory. Per-activity rules live in `AGENTS.md`.

Install on demand, at the pins (`.agents/gsd-{core,pi,path,atlas,browser}.version`):

```bash
bash scripts/bootstrap-gsd.sh --dry-run   # preview the five pinned plans
bash scripts/bootstrap-gsd.sh             # install (per-tool --skip-<tool> flags)
bash scripts/verify-gsd.sh                # pin-vs-installed matrix (OK/MISSING/MISMATCH/DEGRADED)
```

**Clean main:** this branch tracks only the replication pattern — pins,
scripts, hooks, instructions, docs. No installed GSD tree is ever
committed (generated state is gitignored). To start a new project from
this template: copy `main`, run the bootstrap there when GSD is needed,
and verify. The dev branch exercises the full installation locally; new
projects inherit the same scripts, instructions, and governance.

## PR automation, library tags, and the two libraries in main

`main` carries **two libraries** in the same clean pattern — single-home
pin, bootstrap script, verify matrix row, tags: **Living Docs**
(`.agents/living-docs.version`, `scripts/bootstrap-living-docs.sh`,
vendored corpus under `.agents/skills/`, hooks) and the **GSD stack**
(five pins, `scripts/bootstrap-gsd.sh`, `scripts/verify-gsd.sh`). New
projects copy `main` and install either library on demand.

PRs are monitored by `.github/workflows/pr-gate.yml` (ADR 0006): a
changed-only **plan** selects the reusable **lego blocks**
(`block-living-docs`, `block-gsd-pins`); blocks are cached by the sha256
of their inputs (pins + bootstrap scripts), saved only from green runs,
and re-verified against the pins after every restore — reuse from green
`main`, never instead of truth. A single **gate** comment (updated in
place) carries the verdict, block decisions, and lib tags. Adding the
**`automerge`** label opts a same-repo, non-draft PR into an automatic
merge commit once the gate is green. Annotated **`lib/<name>@<version>`**
tags on `main` name each library block's composition; move the tag
whenever its pin moves.

One manual hardening step: enable branch protection on `main` requiring
the `gate` check (.github/workflows/pr-gate.yml) — everything else is
code. Note: bot merges via `GITHUB_TOKEN` do not retrigger push CI
(GitHub limitation); the gate already proved the merged content.

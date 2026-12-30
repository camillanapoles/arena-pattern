---
type: Constitution
title: arena-pattern Constitution
description: Foundational scope, record model, and non-negotiables for the arena-pattern template.
owner: arena-pattern maintainers
status: Ratified
timestamp: 2026-12-29T00:00:00Z
---

# arena-pattern Constitution

<!-- Singular file — no NNNN prefix, not listed as a concept in any index.md.
     It is the bundle's root of trace. Ratified by issue 0001. -->

## Product

`arena-pattern` is a **reusable template for agentic development environments**:
a new project is cloned from it and immediately inherits a governed way of
working — skills for the agent, hooks that enforce the discipline, and a living
decision log — instead of reinventing them per project. A project adopted from
this template replaces this constitution's scope below with its own; the
non-negotiables on *how knowledge is recorded* are inherited as-is.

## Scope Boundaries

**In scope:**

- Project-local agent skills, installed at `.agents/skills/` (plural) from a
  pinned upstream release — see [ADR 0001](adr/0001-adopt-living-docs-under-agents-skills.md).
- Governance hooks: a fail-open pre-commit doc-gate locally, a hard gate in CI
  — see [ADR 0002](adr/0002-fail-open-precommit-and-advisory-fallback-checker.md).
- The `docs/` living-docs bundle: constitution, ADRs, issues, research,
  architecture views, and context — the project's memory.
- Reproducible bootstrap and refresh: `scripts/bootstrap-living-docs.sh`
  driven by the single pin in `.agents/living-docs.version`.

**Explicitly out of scope:**

- Application code scaffolding. This template is stack-agnostic; it governs
  *how* decisions are recorded, never *what* technology a project uses.
- The GSD tooling hinted at by the template's origin note (`gsd + github
  workflow`). Not installed by this bootstrap; tracked as an open question in
  [issue 0001](issues/0001-bootstrap-agentic-template-with-living-docs.md).

**Phase boundaries:**

- Phase 1: this bootstrap — skills, hooks, bundle skeleton, CI gate.
- Phase 2: the first real project adopted from the template fills in its own
  product scope here (by amendment) and deletes the template-era examples.

## Data Model / Schema Foundation

The persisted entities of this template are the record types of the doc trail
and the repository files that carry them. Every record is a markdown file with
OKF frontmatter (`type`, `title`, `description`, `status`, `timestamp`), lives
in exactly one directory, and is reachable from that directory's `index.md`.

```mermaid
erDiagram
    CONSTITUTION ||--o{ ADR : "grounds"
    CONSTITUTION ||--o{ PRD : "grounds (optional)"
    ADR ||--o{ ISSUE : "spawns"
    RESEARCH ||--o{ ADR : "evidence for"
    ISSUE ||--o{ CODE : "implemented by"
    VIEW ||--o{ CODE : "describes"
    CONTEXT ||--o{ ADR : "vocabulary for"
```

The trail is `constitution → PRD (optional) → ADR → issues → code`, fed by
dated research notes and kept honest by living architecture views. The pin
file `.agents/living-docs.version` is the single home of the upstream version;
the vendored skill corpus under `.agents/skills/` is a derived copy of that
pin and is refreshed from it, never edited in place.

## Non-negotiables

- **One home per fact, and that home is indexed.** Every concept, decision, or
  requirement lives in exactly one file, reachable from an `index.md`. No
  orphans, no duplicated prose — cross-reference instead. (`docs/index.md` is
  the bundle root and carries `okf_version: "0.1"`; type indexes carry none.)
- **A material decision ships with its record.** Write an ADR when a future
  reader would pay to rediscover *why* this was chosen over the alternatives.
  Otherwise the choice goes in the active issue's Decision section, in the
  same session it is made. When in doubt, it is an issue.
- **Memory is recorded where it belongs, in the same change.** Method,
  insight, troubleshooting findings, and anti-patterns have designated homes —
  see the mapping in [context/glossary.md](context/glossary.md). Knowledge
  that lives only in chat history does not exist.
- **Edit in place, retire with `Deprecated`, never delete.** Version control
  keeps the history. A record that sets `Superseded`/`Deprecated` stays
  readable; no record file is ever removed.
- **No structural change without its doc.** New module, moved files, schema
  change, new data flow → update the relevant record *and its diagram* in the
  same change. No "document it later."
- **Pin every external tool and skill.** Versions change here only through
  `.agents/living-docs.version`; never track an upstream `main` branch. No
  platform binary is committed to this repository.
- **Docs-first.** Author the body in this repo before publishing to any
  tracker or wiki. The repo file is the source of truth; external copies are
  mirrors.
- **Artifacts in English.** Code, documentation, and commit messages are in
  English; conversation follows the user's language.

## Amendment Log

Amendments are appended here as `## Amendment N — YYYY-MM-DD: summary`; the sections above are not edited once ratified.

## Amendment 1 — 2026-12-29: initial ratification

Ratified by [issue 0001](issues/0001-bootstrap-agentic-template-with-living-docs.md),
which also records the bootstrap method and the decisions taken along the way.

## Amendment 2 — 2026-12-29: adopt GSD Core and GSD Pi under the same pin discipline

The Phase-1 out-of-scope line on GSD tooling is superseded.
[ADR 0003](adr/0003-adopt-gsd-core-and-gsd-pi-pinned-and-bootstrap-installed.md)
adopts both projects pinned (one pin file each), installed by
`scripts/bootstrap-gsd.sh`, with generated install trees and GSD workflow
state gitignored. Living Docs remains the sole decision memory; GSD owns
execution workflow state only, under one authority per state directory.
Tracked by [issue 0002](issues/0002-adopt-gsd-core-and-gsd-pi.md).

## Amendment 3 — 2026-12-29: adopt GSD Path, Atlas, and Browser the same way

[ADR 0004](adr/0004-adopt-gsd-path-atlas-and-browser-pinned-and-bootstrap-installed.md)
extends the adoption to GSD Path (gated pipeline), GSD Atlas (alpha codebase
map), and GSD Browser (native automation binary), each pinned single-home
and installed by the GSD bootstrap. Their generated trees and workflow
state stay gitignored; Atlas' index is derived data, never a second memory,
and the bundle remains the sole decision memory. Tracked by
[issue 0004](issues/0004-adopt-gsd-path-atlas-and-browser-pinned-and-bootstrap-installed.md).

## Amendment 4 — 2026-12-29: compose the five GSD projects for continuous use

[ADR 0005](adr/0005-compose-the-five-gsd-projects-sequentially-and-govern-continuous-use.md)
binds the five adopted tools into one sequential activity loop (Atlas
orients, Path governs, Core executes, Pi runs standalone sessions,
Browser verifies), governed per activity in `AGENTS.md` and drawn in
`docs/architecture/gsd-stack.md`. `main` is ratified as the clean
replication pattern — pins, scripts, hooks, instructions — with
installations on demand from the pins; the dev branch exercises the full
installation locally (generated trees gitignored everywhere). Tracked by
[issue 0005](issues/0005-map-govern-and-verify-the-five-gsd-projects-for-continuous-use.md).

## Amendment 5 — 2026-12-29: govern PRs as lego blocks with a single gate

[ADR 0006](adr/0006-lego-block-pr-automation-with-sha256-cache-and-opt-in-automerge.md)
makes PR verification modular: a changed-only plan selects reusable
blocks (living-docs check, gsd-pins), sha256-keyed caches recycle blocks
built from green runs on `main` (re-verified against pins on restore, so
reuse never bypasses truth), one gate comment carries the verdict, and
merging is automatic only under the per-PR `automerge` opt-in. Library
blocks carry `lib/<name>@<version>` tags on `main` as provenance; `main`
holds both libraries (Living Docs and GSD) in the same clean pattern.
Tracked by
[issue 0006](issues/0006-lego-block-pr-automation-with-sha256-cache-and-opt-in-automerge.md).

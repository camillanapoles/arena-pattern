---
type: Issue
title: Adopt GSD Core and GSD Pi pinned and bootstrap-installed
description: Study each GSD project in isolation, pin both in .agents, and install them through a reproducible bootstrap script under one authority rule.
owner: arena-pattern maintainers
status: closed
labels: [gsd, governance]
timestamp: 2026-12-29T00:00:00Z
---

## Adopt GSD Core and GSD Pi pinned and bootstrap-installed

Close the open question left by [issue 0001](0001-bootstrap-agentic-template-with-living-docs.md):
study GSD Core and GSD Pi each in isolation, ratify their install knowledge,
install both at pinned versions, and record the adoption under the same
discipline as Living Docs. Evidence:
[research 0002](../research/0002-gsd-core-install-and-runtime-survey.md) (Core),
[research 0003](../research/0003-gsd-pi-install-and-runtime-survey.md) (Pi);
decision: [ADR 0003](../adr/0003-adopt-gsd-core-and-gsd-pi-pinned-and-bootstrap-installed.md);
scope ground: [constitution](../constitution.md) Amendment 2.

### Scope

- Included: one isolated research note per project; the upstream install
  guide ratified against the pinned tree; single-home pins for both
  projects; `scripts/bootstrap-gsd.sh` (official installer for Core, pinned
  npm prefix for Pi, `--dry-run`); real installs proven in this sandbox;
  generated trees and workflow state gitignored; AGENTS.md/README pointers;
  architecture view and glossary updates; a dedicated CI pin-smoke workflow.
- Explicitly kept out: vendoring upstream sources or generated trees;
  instituting a GSD milestone (no product work is being planned here);
  provider-backed agent sessions (no credentials in the template);
  global-scope installs as a template default.

### Decision

Made mid-work, recorded here the moment each was taken:

- **Each project gets its own isolated research note** (0002 Core, 0003 Pi),
  cross-linked, rather than one blended note — the maintainer asked for
  per-project knowledge, and their install/state models differ enough that
  blending would blur the authority asymmetry.
- **Default Core runtime is project-local Claude Code** (the runtime whose
  settings file coexists with Living Docs hooks, proven intact in trial);
  `--core-runtime` repeats for pi/codex/etc. Pi-local was also trial-proven.
- **GSD Pi installs to a user prefix, not a project devDependency**: it is a
  standalone agent binary owned by the developer machine (~779 MB tree),
  not a library of this stack-agnostic template.
- **Full Pi install first, `--ignore-scripts` fallback with a warning**: the
  native browser-binary download is egress-blocked in sandboxes; the core
  agent demonstrably works without it. Residual full-install verification
  tracked in [issue 0003](0003-pending-outside-sandbox-verifications-for-pinned-binaries.md).
- **Generated state is scratch in this template** (gitignored wholesale);
  a product repo that wants GSD markdown tracked can unignore deliberately.
- **Troubleshoot finding:** the Core installer's engines field (Node >= 24)
  is advisory at the npx layer — the pinned installer completed on Node 22
  here. CI still standardises on Node 24. Full rows in research 0002/0003.

### Acceptance

- A1 — Pins single-homed and true: `.agents/gsd-core.version` = v1.26.0,
  `.agents/gsd-pi.version` = v1.24.2 (tag, commit, source, npm package).
  Proof: `cat .agents/gsd-core.version .agents/gsd-pi.version`.
- A2 — Bootstrap installs both from the pins: dry-run prints the plan;
  a real run in this sandbox installed Core (claude + pi local trials,
  payload VERSION 1.26.0) and Pi (`gsd --version` 1.24.2 via the fallback
  channel). Proof: `scripts/bootstrap-gsd.sh --dry-run` and the run log.
- A3 — Nothing generated is tracked: `git status` after install shows only
  intended source files. Proof: this commit's tree (no install trees).
- A4 — The bundle stays conformant: fallback checker passes here and
  `living-docs check` passes in CI. Proof: CI runs on this push.
- A5 — Boundary recorded: ADR 0003 authority rule, AGENTS.md pointer,
  constitution Amendment 2, glossary terms, architecture view updated.

### Plan

Approach (unsliced): clone both pinned tags → ratify the install guide →
trial installs in an isolated copy → write isolated research notes →
decide placement/pinning (ADR) → bootstrap script + pins + gitignore →
real installs in this repo → pointers (AGENTS, README, glossary, view,
constitution) → CI smoke workflow → verify → commit.

S1: research 0002/0003 + ADR 0003 | files: `docs/research/`, `docs/adr/` | after: A5 (decision half)
S2: pins + bootstrap + real installs + gitignore | files: `.agents/`, `scripts/`, `.gitignore` | after: A1, A2, A3
S3: pointers + records wiring + CI | files: `AGENTS.md`, `README.md`, `docs/`, `.github/` | after: A4, A5

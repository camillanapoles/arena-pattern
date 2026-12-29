---
type: Issue
title: Adopt GSD Path, Atlas, and Browser pinned and bootstrap-installed
description: Study each of the three projects in isolation, pin all three, install what the sandbox allows, and prove the rest in CI under the same bootstrap discipline.
owner: arena-pattern maintainers
status: closed
labels: [gsd, governance]
timestamp: 2026-12-29T00:00:00Z
---

## Adopt GSD Path, Atlas, and Browser pinned and bootstrap-installed

Repeat the ADR 0003 adoption pattern for the next three Open GSD projects,
each understood in isolation first: GSD Path
([research 0004](../research/0004-gsd-path-install-and-pipeline-survey.md)),
GSD Atlas ([research 0005](../research/0005-gsd-atlas-install-and-codebase-map-survey.md)),
GSD Browser ([research 0006](../research/0006-gsd-browser-install-and-automation-survey.md)).
Install knowledge ratified by analogy to the GSD Core install guide;
decision: [ADR 0004](../adr/0004-adopt-gsd-path-atlas-and-browser-pinned-and-bootstrap-installed.md);
ground: [constitution](../constitution.md) Amendment 3.

### Scope

- Included: one isolated research note per project; pins for all three;
  bootstrap sections 3–5 (Path official installer, Atlas prefix + init,
  Browser full-then-fallback npm); sandbox trials for each; generated
  state gitignored; AGENTS/README/glossary/architecture pointers; CI
  smoke extended to all three pins; residuals appended to issue 0003.
- Explicitly kept out: running a live Path pipeline milestone; building an
  Atlas index on a compliant host (sandbox Node is too old — recorded);
  Browser skill-pack registration and real automation (dev-machine steps);
  GSD Path's desktop daemon and Browser's experimental stealth backends.

### Decision

Made mid-work, recorded the moment each was taken:

- **Atlas is adopted as a pinned alpha, knowingly** — the pin carries
  `-alpha.1`, the bootstrap prints [ALPHA], and indexing activation waits
  for a Node >= 24.16 host (issue 0003). Waiting for stable was rejected in
  ADR 0004: the maintainer directed adoption now.
- **Browser's sandbox truth is wrapper-only** — unlike GSD Pi, its CLI does
  nothing without the postinstall binary, so the bootstrap fallback is a
  warning, not a silent success; `--browser-full` exists for hard gates,
  and CI (with release egress) proves the full channel.
- **Atlas init runs in user scope, contained in trials** — proven against a
  fake HOME first (zero repo writes, backups beside changed files), then
  wired into the bootstrap as upstream intends; `--dry-run` previews it.
- **Path defaults to the Claude host locally** like GSD Core; its
  Codex-local skills would land in the canonical `.agents/skills` root, so
  those generated names are gitignored explicitly.
- **Troubleshoot pattern repeats:** release-asset egress is the sandbox's
  recurring blocker (Living Docs binary, Pi browser binary, now Browser
  itself) — one more evidence row for the CI-proves-downloads doctrine.

### Acceptance

- A1 — Pins single-homed and true: gsd-path v1.7.1, gsd-atlas
  v0.1.0-alpha.1, gsd-browser v0.2.4 (tag, commit, source, package).
  Proof: `cat .agents/gsd-path.version .agents/gsd-atlas.version .agents/gsd-browser.version`.
- A2 — Bootstrap covers all five GSD tools: dry-run prints five plans;
  the sandbox real run installs Path skills (doctor Healthy, VERSION ==
  pin) and Atlas (version + init), and reaches the documented Browser
  fallback with a warning. Proof: bootstrap run logs on this change.
- A3 — Nothing generated is tracked: `git status` after installs shows
  only intended source files. Proof: this commit's tree.
- A4 — CI proves the full channels: `gsd-pins` green including Browser's
  full native install; `living-docs check` still green. Proof: CI runs.
- A5 — Records conformant and wired: three research notes, ADR 0004,
  constitution Amendment 3, glossary terms, architecture view, AGENTS.md
  and README pointers, roll-up entries, indexes.

### Plan

Approach (unsliced): clone and read each project in isolation → ratify
install knowledge by analogy to the Core guide → trial-install each in a
contained way (fake HOME for Atlas init, isolated copy for Path) → isolated
research notes → ADR → pins + bootstrap extension + gitignore → real
bootstrap run here → pointers and CI → verify → commit.

S1: research 0004/0005/0006 + ADR 0004 | files: `docs/research/`, `docs/adr/` | after: A5 (decision half)
S2: pins + bootstrap sections + gitignore + real runs | files: `.agents/`, `scripts/`, `.gitignore` | after: A1, A2, A3
S3: pointers, constitution, glossary, view, CI, issue 0003 residuals | files: `AGENTS.md`, `README.md`, `docs/`, `.github/` | after: A4, A5

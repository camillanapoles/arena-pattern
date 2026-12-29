---
type: ADR
title: Adopt GSD Path, Atlas, and Browser pinned and bootstrap-installed
description: Extend the pin-and-bootstrap adoption to GSD Path, Atlas (explicitly alpha), and Browser, with generated state gitignored and the Living Docs bundle still the sole decision memory.
owner: arena-pattern maintainers
status: Accepted
tags: [governance, gsd, installation]
timestamp: 2026-12-29T00:00:00Z
---

# 0004. Adopt GSD Path, Atlas, and Browser pinned and bootstrap-installed

## Context

After GSD Core and GSD Pi (ADR 0003), the maintainer directed the same
structured discovery for three more Open GSD projects, each studied in
isolation: GSD Path (disk-backed idea-to-shipped pipeline),
[research 0004](../research/0004-gsd-path-install-and-pipeline-survey.md);
GSD Atlas (live cited codebase map over MCP/CLI/Skill),
[research 0005](../research/0005-gsd-atlas-install-and-codebase-map-survey.md);
and GSD Browser (native CDP browser-automation binary),
[research 0006](../research/0006-gsd-browser-install-and-automation-survey.md).
Install knowledge was ratified by analogy to the GSD Core install guide
(official installer per host, local vs global, doctor/dry-run patterns).

Three constraints shape the adoption: Atlas is an explicit **alpha** (no
stable date, Windows unsupported, some tools not built, indexing hard-gated
on Node >= 24.16); Browser's npm package is a wrapper whose native binary
arrives via a release-asset postinstall that restricted-egress sandboxes
cannot fetch (CI and dev machines can); Path's project-local Codex skills
would land in `.agents/skills`, this template's canonical corpus dir.

## Decision

We will extend the ADR 0003 pattern to all three:

- **Single-home pins:** `.agents/gsd-path.version` (v1.7.1),
  `.agents/gsd-atlas.version` (v0.1.0-alpha.1 — alpha in the version string
  itself), `.agents/gsd-browser.version` (v0.2.4). Bumps only there.
- **`scripts/bootstrap-gsd.sh` gains three sections:** Path via its official
  installer at the pin (project-local Claude skills by default, VERSION
  verified); Atlas via pinned npm prefix install plus `gsd-atlas init`
  user-scope registration (version verified; indexing needs Node >= 24.16
  on the host — stated, not faked); Browser via pinned npm install trying
  the full postinstall first, falling back to wrapper-only with a warning
  (`--browser-full` makes the fallback fatal). Each has a `--skip-<tool>`.
- **Generated state stays gitignored:** Path pipeline state and skills,
  Atlas project-local module overrides, and any Atlas backup files. Atlas'
  index/store is derived, regenerable data in user dirs — never a memory.
- **Boundary unchanged and extended:** `docs/` remains the sole decision
  memory. Path state is execution pipeline memory (scratch here), Atlas is
  a cited map *of* the repo (including its ADR citations), Browser is a
  stateless tool binary. None becomes a second home for decisions.
- **CI proves what the sandbox cannot:** the `gsd-pins` workflow gains the
  Path local install + doctor-version check, the Atlas version/lang smoke,
  and the Browser full install (release download completes on GitHub
  runners) with `--version` checked against the pin.

**Rejected alternatives:**

- *Waiting for Atlas stable* — adoption was directed now; the alpha status
  is carried explicitly in the pin, bootstrap output, and this record.
- *Vendoring Path skills or Browser wrapper sources* — installer-generated
  or binary-downloaded artifacts regenerate from pins; committing forks them.
- *Treating Atlas' index as project memory* — it is a derived projection
  of the repo (like an index file); the bundle stays authoritative.
- *Skipping Browser because the sandbox cannot fetch it* — the Living Docs
  precedent: pin it, prove the full channel in CI, track the local residual.

## Consequences

**Easier / gained:**

- The template's agent environment now spans pipeline (Path), codebase map
  (Atlas), and browser automation (Browser) beside Core/Pi/Living Docs —
  every version reproducible from `.agents/*.version` pins.
- Install knowledge for all three is ratified per project, with sandbox
  trial evidence and honest failure modes on record.

**Harder / accepted trade-offs:**

- Atlas alpha churn must be expected at every pin bump; its host hard-gate
  (Node >= 24.16 for indexing) splits "installed" from "indexing" states.
- Browser is wrapper-only in restricted environments until a full install
  runs somewhere with release egress (CI proves the channel; dev machines
  run it for real use) — tracked in issue 0003.

**Follow-ups:**

- Dev-machine residuals in
  [issue 0003](../issues/0003-pending-outside-sandbox-verifications-for-pinned-binaries.md):
  Path live pipeline smoke, Atlas build on Node >= 24.16, Browser skill/MCP
  registration and a real automation run.

## Verification

**Implementation impact:** three pin files, `scripts/bootstrap-gsd.sh`
(sections 3–5), `.gitignore`, `.github/workflows/gsd.yml`, `AGENTS.md`,
`README.md`, `docs/` records (this ADR, research 0004–0006, issue 0004).

**Verification criteria:**

- `scripts/bootstrap-gsd.sh --dry-run` prints all five pinned plans.
- Sandbox proofs: Path installer + doctor Healthy at the pin; Atlas
  `--version`/`lang list`/`init` (dry and real, fake-HOME contained) and
  the honest Node-22 build refusal; Browser wrapper-only fallback with the
  missing-binary message observed.
- CI proofs: `gsd-pins` green including the Browser full install;
  `living-docs check` still green.
- Fitness functions: `.github/workflows/gsd.yml`, `.github/workflows/living-docs.yml`.

# References

[1] [GSD Path — open-gsd/gsd-path](https://github.com/open-gsd/gsd-path). Available at: https://github.com/open-gsd/gsd-path. Accessed on: 2026-12-29.
[2] [GSD Atlas — open-gsd/gsd-atlas](https://github.com/open-gsd/gsd-atlas). Available at: https://github.com/open-gsd/gsd-atlas. Accessed on: 2026-12-29.
[3] [GSD Browser — open-gsd/gsd-browser](https://github.com/open-gsd/gsd-browser). Available at: https://github.com/open-gsd/gsd-browser. Accessed on: 2026-12-29.

---
type: Research
title: GSD five-project functional map and sequential workflow
description: Verification matrix of the five pinned GSD tools against their installs, their sequential composition for continuous template use, and evidence that main stays clean.
status: Accepted
tags: [governance, gsd, installation]
timestamp: 2026-12-29T00:00:00Z
---

# 0007. GSD five-project functional map and sequential workflow

## Question

Are all five adopted GSD tools actually documented and installed at their
pins, how do they compose functionally in sequence for continuous use in
new projects generated from this template, and is `main` still a clean
replication pattern (instructions and scripts only, installs on demand)?
Feeds
[ADR 0005](../adr/0005-compose-the-five-gsd-projects-sequentially-and-govern-continuous-use.md)
and [issue 0005](../issues/0005-map-govern-and-verify-the-five-gsd-projects-for-continuous-use.md).

## Method

On 2026-12-29, in the dev environment of this template: read the five
pin files in `.agents/`; queried each installed artifact for its real
version (payload `VERSION` files and CLI `--version` output); grepped the
bundle for per-tool documentation coverage; listed tracked paths on
`origin/main` filtering for generated GSD trees; re-ran the bootstrap
dry-run plan for all five sections.

## Findings

| Finding | Evidence | Confidence |
|---|---|---|
| Verification matrix — pin vs installed vs documented: GSD Core v1.26.0 / 1.26.0 / research 0002 + ADR 0003; GSD Pi v1.24.2 / 1.24.2 / research 0003 + ADR 0003; GSD Path v1.7.1 / 1.7.1 / research 0004 + ADR 0004; GSD Atlas v0.1.0-alpha.1 / 0.1.0-alpha.1 / research 0005 + ADR 0004; GSD Browser v0.2.4 / wrapper-only here / research 0006 + ADR 0004. Four of five installed artifacts match their pins exactly in this environment; Browser's native binary is absent here (sandbox egress) and present wherever the full install ran — the `gsd-pins` CI workflow checks exactly that. | Pin files; `VERSION` files; `--version` outputs; doc grep, 2026-12-29 | high |
| The five tools are individually documented but were not yet mapped as one functional sequence: no record stated the order in which an activity should engage them, so continuous use risked ad-hoc, per-session invention. | Bundle grep: cross-tool sequencing absent before this note | high |
| Sequential composition that fits each tool's nature: **Atlas orients** (map code and ADR citations before touching anything), **Path governs** (gated milestone pipeline when the work is milestone-shaped), **Core executes** (default spec-driven phase loop in the harness), **Pi runs standalone sessions** (local-first agent for execution/review rounds), **Browser verifies** (CDP evidence for UI-affecting work). The loop closes in the Living Docs bundle: evidence and decisions are recorded in `docs/`, never left inside tool state. | Tool surveys 0002–0006; upstream role statements | medium |
| `main` is clean: `git ls-tree` on `origin/main` contains no generated GSD tree (no generated skills trees under the claude skills tree, no core payload tree, no pipeline state dir, no atlas module dir) — only pins, scripts, hooks, and docs. Generated state is gitignored on every branch; the dev branch merely exercises the full installation locally. | `git ls-tree -r origin/main` filtered, 2026-12-29 | high |
| Install-on-demand already works per tool (bootstrap sections with `--skip-<tool>`, re-targetable prefixes/runtimes, dry-run plans), but nothing re-verified pin-vs-installed after the fact in the dev environment — drift between a pin bump and a stale local install would be silent. | Bootstrap dry-run output; absence of a verify step | high |

## Implications

Adopt the sequence and the continuous-use governance rules in
[ADR 0005](../adr/0005-compose-the-five-gsd-projects-sequentially-and-govern-continuous-use.md):
per-activity rules in `AGENTS.md`, the flow drawn in the architecture
view `docs/architecture/gsd-stack.md`, a `scripts/verify-gsd.sh` matrix
(re-run in CI), and the clean-`main` doctrine stated where template users
will read it first (`README.md`). Residual dev-machine activations stay
tracked in
[issue 0003](../issues/0003-pending-outside-sandbox-verifications-for-pinned-binaries.md).

## Open Questions

- Path and Atlas approval/activation semantics on a compliant host
  (live pipeline smoke; index build on Node >= 24.16) — issue 0003.
- Whether Browser evidence should become a hard gate for UI PRs in CI
  (needs a reachable Chrome in the runner) — revisit after first real
  automation use on a dev machine.

# References

[1] [GSD Core — open-gsd/gsd-core](https://github.com/open-gsd/gsd-core). Available at: https://github.com/open-gsd/gsd-core. Accessed on: 2026-12-29.
[2] [GSD Pi — open-gsd/gsd-pi](https://github.com/open-gsd/gsd-pi). Available at: https://github.com/open-gsd/gsd-pi. Accessed on: 2026-12-29.
[3] [GSD Path — open-gsd/gsd-path](https://github.com/open-gsd/gsd-path). Available at: https://github.com/open-gsd/gsd-path. Accessed on: 2026-12-29.
[4] [GSD Atlas — open-gsd/gsd-atlas](https://github.com/open-gsd/gsd-atlas). Available at: https://github.com/open-gsd/gsd-atlas. Accessed on: 2026-12-29.
[5] [GSD Browser — open-gsd/gsd-browser](https://github.com/open-gsd/gsd-browser). Available at: https://github.com/open-gsd/gsd-browser. Accessed on: 2026-12-29.

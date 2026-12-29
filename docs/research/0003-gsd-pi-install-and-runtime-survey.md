---
type: Research
title: GSD Pi install and state-model survey
description: How the standalone GSD Pi agent installs, where its database-authoritative state lives, and how it coexists with GSD Core.
status: Accepted
tags: [gsd-pi, installation, runtimes]
timestamp: 2026-12-29T00:00:00Z
---

# 0003. GSD Pi install and state-model survey

## Question

What is GSD Pi, how does it install, where does its project state live and
which artifact is authoritative there, and how does it coexist with GSD Core
in the same project? Feeds
[ADR 0003](../adr/0003-adopt-gsd-core-and-gsd-pi-pinned-and-bootstrap-installed.md)
and [issue 0002](../issues/0002-adopt-gsd-core-and-gsd-pi.md).

## Method

On 2026-12-29: read the upstream README, the getting-started and
tool-switching user docs, and the configuration doc; cloned tag `v1.24.2`
(commit `2d7848c883b2ae2aea88efc8c5e3403a444acfdf`); checked npm metadata;
and ran real installs in this sandbox (Node v22.22.3): a full install, then
the `--ignore-scripts` channel, verifying the binary afterwards.

## Findings

| Finding | Evidence | Confidence |
|---|---|---|
| GSD Pi is a standalone local-first coding agent (binary `gsd`): terminal agent, autonomous milestone workflow, worktree-aware Git automation, multi-provider routing; MIT; npm `@opengsd/gsd-pi`, latest release v1.24.2 (2026-12-29); engines Node >= 22.19.0 (satisfied here). | Upstream README and package metadata | high |
| Install channels: guided `npx @opengsd/gsd-pi` installer (scripted form `--yes`), direct `npm install -g`, or pnpm. The template pins the version instead of tracking latest. | Upstream README, Install section | high |
| The package is large: 267 MB unpacked per npm metadata; an installed tree measured ~779 MB (256 packages incl. platform natives). It is installed per machine, never committed. | npm metadata; trial install size | high |
| The full install's postinstall downloads a browser-automation native binary (gsd-browser v0.2.4) from GitHub releases; in this sandbox that host is unreachable (certificate/connect failure) — the same egress class as the Living Docs asset host in research 0001. | Trial install log, 2026-12-29 | high |
| The `--ignore-scripts` channel installs cleanly and the core agent works: `gsd --version` printed 1.24.2 after a first-run self-repair of internal package links. Browser features fall back when the native engine is absent. | Trial install + version run; configuration doc | high |
| Retry trap: running `--ignore-scripts` over a prefix left by the failed full install leaves the `gsd` entry non-executable (exit 126) — npm does not re-extract the package it thinks is present. The bootstrap cleans the package dir before the fallback retry and chmod-guards the entry script. | Bootstrap run, 2026-12-29 (first attempt exit 126; fixed and re-proven) | high |
| Project memory lives in the GSD state directory: GSD Pi treats its SQLite database as canonical and the markdown files as projections — it never implicitly imports modeled markdown at startup; drifted projections are quarantined, not imported. | Tool-switching doc, "The shared contract" | high |
| GSD Core holds the opposite authority (modeled markdown is the truth) over the same state directory. The safe switch workflow is commit-before-switching, then the other tool; bridges are the sync, doctor and migrate commands. | Tool-switching doc, full read | high |
| GSD Pi can explicitly migrate a GSD Core planning layout (flat-phases) into its model, then projects back to the recorded layout; un-modeled docs are pass-through and never overwritten. | Tool-switching doc, planning-layout section | high |
| Automation entry point exists (`gsd quick` with JSON output and meaningful exit codes) but needs a configured model provider; not exercised here (no credentials in the template). | Upstream README, session commands | medium |

## Implications

GSD Pi joins the template as a pinned, prefix-installed binary driven by
`scripts/bootstrap-gsd.sh` (full install first, `--ignore-scripts` fallback
with a warning), never as committed files. The authority asymmetry with
GSD Core becomes an explicit template rule in
[ADR 0003](../adr/0003-adopt-gsd-core-and-gsd-pi-pinned-and-bootstrap-installed.md):
one authority per state directory, commit before switching tools, and the
Living Docs bundle — not GSD state — remains the decision memory. The
blocked native-binary download is a sandbox egress limitation, tracked for a
dev machine in [issue 0003](../issues/0003-pending-outside-sandbox-verifications-for-pinned-binaries.md).

## Open Questions

- Full install (with the browser native binary) and a provider-backed
  `gsd quick` smoke need a dev machine with release-asset egress and
  credentials — see issue 0003.
- Sizing: a ~779 MB per-machine install is accepted for the standalone
  agent; revisit if the prefix install becomes a CI burden (CI smokes only
  the version-reported binary path with `--ignore-scripts`).

# References

[1] [GSD Pi — open-gsd/gsd-pi](https://github.com/open-gsd/gsd-pi). Available at: https://github.com/open-gsd/gsd-pi. Accessed on: 2026-12-29.
[2] [Switching between gsd-core and gsd-pi](https://github.com/open-gsd/gsd-pi/blob/main/docs/user-docs/switching-between-gsd-tools.md). Available at: https://github.com/open-gsd/gsd-pi/blob/main/docs/user-docs/switching-between-gsd-tools.md. Accessed on: 2026-12-29.
[3] [@opengsd/gsd-pi on npm](https://www.npmjs.com/package/@opengsd/gsd-pi). Available at: https://www.npmjs.com/package/@opengsd/gsd-pi. Accessed on: 2026-12-29.

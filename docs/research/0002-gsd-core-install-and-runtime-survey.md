---
type: Research
title: GSD Core install and runtime survey
description: How the GSD Core installer transforms the framework per runtime, what a local install writes, and the coexistence constraints for this template.
status: Accepted
tags: [gsd-core, installation, runtimes]
timestamp: 2026-12-29T00:00:00Z
---

# 0002. GSD Core install and runtime survey

## Question

What is GSD Core, how does its official installer work per runtime, what does
a project-local install write, and what pinning/coexistence constraints does
that impose on this template? Feeds
[ADR 0003](../adr/0003-adopt-gsd-core-and-gsd-pi-pinned-and-bootstrap-installed.md)
and [issue 0002](../issues/0002-adopt-gsd-core-and-gsd-pi.md).

## Method

On 2026-12-29: read the upstream README and the install guide ("Install GSD
Core on your runtime", branch `next`, 717 lines — ratified against the
v1.26.0 tag tree, which differs only in later hook-coverage prose); cloned tag
`v1.26.0` (commit `c155d2a20a4fab25fece28eb36655259b918cd8d`); checked the npm
package metadata; and ran two trial installs in an isolated copy of this
template — Claude Code local and Pi local — under Node v22.22.3, inspecting
the written trees and the shared settings file afterwards.

## Findings

| Finding | Evidence | Confidence |
|---|---|---|
| GSD Core is a spec-driven phase-loop framework (Discuss, Plan, Execute, Verify, Ship) for Claude Code, Codex, OpenCode, Pi, Cursor, Copilot and more; MIT; npm `@opengsd/gsd-core`, latest release v1.26.0 (2026-12-26). | Upstream README and package metadata; npm registry metadata | high |
| The installer is mandatory: sources ship in Claude Code frontmatter and the installer transforms them per runtime (frontmatter conversion, TOML agents, colour/tool handling). Copying source agent/command dirs raw causes schema errors — upstream forbids it. | Install guide, "Why the installer is required" | high |
| Pinned project-local form: `npx @opengsd/gsd-core@<version> --<runtime> --local`; `--global` writes the user config root instead. Local settings take precedence over global. | Install guide, per-runtime sections | high |
| Engines declare Node >= 24 / npm >= 10, but the pinned installer completed on Node v22.22.3 in the trial (engines is advisory at the npx layer). Node 24 remains the supported target. | Trial install, exit 0 | high |
| A Claude local install writes a large generated tree under the project `.claude/` dir: 925 files / ~20 MB in the trial (73 `gsd-*` commands, 36 agents, hooks, scripts, a versioned payload dir and file/state manifests). | Trial tree inspection; payload VERSION file reads 1.26.0 | high |
| The shared settings file stayed untouched by the local install: GSD wrote its local settings beside it, and the pre-existing Living Docs SessionStart/PostToolUse entries remained intact. GSD manages only hooks calling its own scripts. | Trial diff of the settings file before/after | high |
| A Pi local install writes a similar ~20 MB tree (extension plus one skill per command, invoked as `/skill:gsd-*`); agent-role steps fail closed on Pi because Pi has no subagent dispatch API. | Trial tree; install guide, pi section | high |
| The native Claude Code plugin path is additive (namespaced skills) but install-time configuration is never applied there; the npm installer path stays canonical for configured installs. | Install guide, native plugin section | high |
| Installing both global and local scopes makes the global skill win the `/gsd-*` trigger (shadow advisory) — a template should standardise on `--local` only. | Install guide, Claude Code section | high |
| No workflow state is created at install time; the planning state directory appears when a project is started (`/gsd-new-project` / `/gsd-onboard`). | Trial: no state dir after install | medium |

## Implications

GSD Core enters the template exactly like Living Docs entered it: a pin file
as the single home of the version, an official-channel install driven by
`scripts/bootstrap-gsd.sh`, and its generated trees gitignored rather than
committed (20 MB per runtime, regenerated from the pin). The default runtime
is project-local Claude Code; other runtimes are repeatable flags. Its state
authority interacts with GSD Pi's — see
[research 0003](0003-gsd-pi-install-and-runtime-survey.md) and
[ADR 0003](../adr/0003-adopt-gsd-core-and-gsd-pi-pinned-and-bootstrap-installed.md).

## Open Questions

- Activation smoke in a real Claude Code / Pi session (restart, run a GSD
  command in a scratch project) is unverifiable in this sandbox — tracked in
  [issue 0003](../issues/0003-pending-outside-sandbox-verifications-for-pinned-binaries.md).
- Hook coverage varies by runtime version (e.g. Codex hook events need a
  recent CLI); per-dev-machine runtime versions are out of template scope.

# References

[1] [GSD Core — open-gsd/gsd-core](https://github.com/open-gsd/gsd-core). Available at: https://github.com/open-gsd/gsd-core. Accessed on: 2026-12-29.
[2] [Install GSD Core on your runtime](https://raw.githubusercontent.com/open-gsd/gsd-core/next/docs/how-to/install-on-your-runtime.md). Available at: https://raw.githubusercontent.com/open-gsd/gsd-core/next/docs/how-to/install-on-your-runtime.md. Accessed on: 2026-12-29.
[3] [@opengsd/gsd-core on npm](https://www.npmjs.com/package/@opengsd/gsd-core). Available at: https://www.npmjs.com/package/@opengsd/gsd-core. Accessed on: 2026-12-29.

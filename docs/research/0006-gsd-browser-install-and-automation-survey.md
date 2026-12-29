---
type: Research
title: GSD Browser install and automation survey
description: How the native GSD Browser binary is distributed and installed per channel, why the sandbox cannot fetch it, and where its skills fit the GSD installer pattern.
status: Accepted
tags: [gsd-browser, installation, runtimes]
timestamp: 2026-12-29T00:00:00Z
---

# 0006. GSD Browser install and automation survey

## Question

What is GSD Browser, how is its single native binary distributed and
installed per channel (by analogy to the GSD Core install guide), and what
did the sandbox install trials prove or block? Feeds
[ADR 0004](../adr/0004-adopt-gsd-path-atlas-and-browser-pinned-and-bootstrap-installed.md)
and [issue 0004](../issues/0004-adopt-gsd-path-atlas-and-browser-pinned-and-bootstrap-installed.md).

## Method

On 2026-12-29: read the upstream README install and command sections;
cloned tag `v0.2.4` (commit `3c899b859675f015972ba323b485d709d7db93a5`);
checked npm metadata and the package's postinstall script; ran a full npm
install and an `--ignore-scripts` install to a prefix, then executed the
resulting wrapper to observe its behaviour without the native binary.

## Findings

| Finding | Evidence | Confidence |
|---|---|---|
| GSD Browser is a fast native (Rust) browser-automation CLI for AI agents, powered by Chrome DevTools Protocol: navigation, interaction, screenshots, accessibility, network mocking, visual diffing, test generation and more from one binary. Dual-licensed MIT OR Apache-2.0; release v0.2.4 (2026-12-26), tags and npm aligned. | Upstream README; package metadata | high |
| Command counts are stated inconsistently across surfaces (63 in the repository description, 92 in the npm package description) — the pinned binary's own help/version output is the only trustworthy count. | Repo vs npm metadata, 2026-12-29 | high |
| The npm package is a thin wrapper (~83 KB unpacked): its postinstall downloads the platform native binary from GitHub releases and sha256-verifies it against a checksums file shipped in the package. Prebuilt release assets per platform and a Cargo source build are the other channels; crates.io is not yet published. | npm metadata; postinstall script read | high |
| The full install fails in this sandbox: the release-asset download dies with a certificate/connect error — the same egress class as the Living Docs asset host (research 0001) and the GSD Pi postinstall (research 0003). There is no Cargo toolchain here to build from source either. | Trial install log, 2026-12-29 | high |
| The `--ignore-scripts` channel installs the wrapper cleanly, but the CLI then exits with an explicit missing-binary message — the wrapper is useless without its postinstall download, unlike GSD Pi's core binary. | Trial wrapper run | high |
| Ecosystem role by analogy to the Core install guide: GSD Pi depends on this exact npm package/version (its postinstall failure in research 0003 is this download), GSD Core documentation invokes browser commands for UI phases, and GSD Browser ships an Agent Skill pack plus an MCP path and an optional Codex plugin through its one-line installer. | GSD Pi dependency; Core docs mentions; upstream README | medium |
| The upstream README's own "current release" section is stale (claims older 0.1.x latest versions against the actual 0.2.4 registry/tag state) — trust registry and tag metadata over README prose when pinning. | README vs npm/git metadata | high |
| Experimental stealth/alternative backends exist upstream and are labelled experimental; out of template scope. Real automation additionally needs a Chrome/Chromium reachable over CDP — an environment prerequisite, not an install artefact. | Upstream README, stealth section | medium |

## Implications

GSD Browser joins as a pinned native binary with the same honest split as
the Living Docs binary: the full channel (npm postinstall) is proven where
release egress exists — CI, since GitHub-hosted runners have it — while the
sandbox can only prove the wrapper and enumerate the failure. The bootstrap
 therefore tries full, falls back to wrapper-only with a warning, and gates
hard only under `--browser-full`. Skill/MCP registration smoke on a dev
machine is tracked in
[issue 0003](../issues/0003-pending-outside-sandbox-verifications-for-pinned-binaries.md).

## Open Questions

- Does the CI full install (release download + checksum) pass on the pinned
  version? Answered by the gsd-pins workflow on this change; the sandbox
  answer is recorded above either way.
- Skill-pack registration (one-line installer) per host remains a
  dev-machine step; the npm binary alone does not register skills.

# References

[1] [GSD Browser — open-gsd/gsd-browser](https://github.com/open-gsd/gsd-browser). Available at: https://github.com/open-gsd/gsd-browser. Accessed on: 2026-12-29.
[2] [@opengsd/gsd-browser on npm](https://www.npmjs.com/package/@opengsd/gsd-browser). Available at: https://www.npmjs.com/package/@opengsd/gsd-browser. Accessed on: 2026-12-29.
[3] [Install GSD Core on your runtime (installer pattern by analogy)](https://raw.githubusercontent.com/open-gsd/gsd-core/next/docs/how-to/install-on-your-runtime.md). Available at: https://raw.githubusercontent.com/open-gsd/gsd-core/next/docs/how-to/install-on-your-runtime.md. Accessed on: 2026-12-29.

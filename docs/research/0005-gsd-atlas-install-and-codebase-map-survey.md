---
type: Research
title: GSD Atlas install and codebase-map survey
description: How the alpha GSD Atlas installs and registers with hosts, where its index lives, and which Node version its resident host hard-requires.
status: Accepted
tags: [gsd-atlas, installation, runtimes]
timestamp: 2026-12-29T00:00:00Z
---

# 0005. GSD Atlas install and codebase-map survey

## Question

What is GSD Atlas, how does it install and register with agent hosts, where
does its index live, and what maturity/version constraints does an adopter
accept? Feeds
[ADR 0004](../adr/0004-adopt-gsd-path-atlas-and-browser-pinned-and-bootstrap-installed.md)
and [issue 0004](../issues/0004-adopt-gsd-path-atlas-and-browser-pinned-and-bootstrap-installed.md).

## Method

On 2026-12-29: read the upstream README and the CLI/init reference sections;
cloned tag `v0.1.0-alpha.1` (commit `28fce20feea1395b1910229a14063549fac3aecf`);
checked npm metadata; installed the pinned package to a prefix under Node
v22.22.3; ran `--version`, `lang list`, a dry-run `init`, a real `init`
against a fake HOME with stub host configs, and a `build` attempt in an
isolated copy of this template.

## Findings

| Finding | Evidence | Confidence |
|---|---|---|
| GSD Atlas builds a local, cited index of a TypeScript/JavaScript repository and answers where symbols are defined, who refers to them, and what depends on them — via CLI, a stdio MCP server, and Agent Skills (its Guide answers before a change). MIT; npm `@opengsd/gsd-atlas`. | Upstream README; package metadata | high |
| Maturity is explicitly alpha: version 0.1.0-alpha.1, no stable date promised, Windows unsupported in the alpha, several tools answer not-built, and blocking only happens after a human confirms the environment profile. Adopting now means adopting an alpha knowingly. | Upstream README, Status section | high |
| Engines declare Node >= 24.16.0 because older Node truncates TEXT at embedded NULs in node:sqlite; the resident host enforces this hard (a build attempt on Node 22 failed with a precise diagnostic), while install, `--version`, `lang list` and `init` work on Node 22 (observed). | Trial outputs, 2026-12-29 | high |
| `gsd-atlas init` is the registration step (user scope): it detects host configs (Claude, Cursor, Codex), registers the MCP server, installs hooks and copies two skills (the Atlas Guide skill and a module-author skill), saving byte-identical backups beside changed files. It supports `--dry-run` and `--remove`. In the trial it wrote nothing inside the project repo. | Trial init against a fake HOME; CLI reference | high |
| With no detected host config, init reports every host skipped and still succeeds — the safe behaviour for headless/CI machines. Codex hooks additionally do nothing until a person trusts them in the host UI. | Trial dry-run + real init output | high |
| Docs-first design by analogy with GSD Core's installer story: the index is created only by an explicit `build` command; a per-user resident host then serves CLI/MCP/hooks; freshness is handled by reconciliation, and indexing itself needs no network (telemetry: none stated). | Upstream README; CLI reference | medium |
| Storage is user-scoped (cache/state dirs under HOME); inside a repo, the project-local `.gsd-atlas/` dir holds language-module overrides, and built-in modules declare ADR directories including `docs/adr` — Atlas can find code that cites an ADR, complementing Living Docs impact queries. | CLI reference; `lang list` output | high |
| Skills also ship standalone in the package for manual, per-project copying (e.g. a project skills dir or a one-run plugin dir) — an alternative to init's user-scope install. | Upstream install-the-skills guide | high |

## Troubleshoot logged

- Symptom: the first CI run of the `gsd-pins` workflow failed only in the
  Atlas smoke step while the install itself succeeded. Cause: the step
  assumed `--version` prints a bare version and compared by exact equality,
  but the CLI prints a prefixed string (`gsd-atlas 0.1.0-alpha.1`). Fix:
  match the pinned version as a substring of the output (same hardening
  applied pre-emptively to the Browser step). Lesson recorded: verify
  against each CLI's actual output format, never assume bare versions —
  the bootstrap's own check already greps, which is why the sandbox run
  passed while CI initially did not.

## Implications

Atlas joins pinned but explicitly as an alpha: `scripts/bootstrap-gsd.sh`
section 4 does the prefix install plus `init` registration, verifies
`--version`, and states the Node >= 24.16 requirement for indexing. The
index itself is derived data (regenerable by `build`), never a second
memory: the bundle in `docs/` stays authoritative, Atlas is its cited map.
Indexing activation on a compliant host is tracked in
[issue 0003](../issues/0003-pending-outside-sandbox-verifications-for-pinned-binaries.md).

## Open Questions

- A real `build` + questions round-trip needs a Node >= 24.16 host and a
  TypeScript/JavaScript repo; this template has neither TS sources nor such
  a host in the sandbox.
- Alpha churn: expect breaking changes between alpha pins; re-read the
  alpha-limitations reference on every bump.

# References

[1] [GSD Atlas — open-gsd/gsd-atlas](https://github.com/open-gsd/gsd-atlas). Available at: https://github.com/open-gsd/gsd-atlas. Accessed on: 2026-12-29.
[2] [@opengsd/gsd-atlas on npm](https://www.npmjs.com/package/@opengsd/gsd-atlas). Available at: https://www.npmjs.com/package/@opengsd/gsd-atlas. Accessed on: 2026-12-29.
[3] [Install GSD Core on your runtime (installer pattern by analogy)](https://raw.githubusercontent.com/open-gsd/gsd-core/next/docs/how-to/install-on-your-runtime.md). Available at: https://raw.githubusercontent.com/open-gsd/gsd-core/next/docs/how-to/install-on-your-runtime.md. Accessed on: 2026-12-29.

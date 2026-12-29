---
type: Research
title: GSD Path install and pipeline survey
description: How the GSD Path installer works per host, what a local skills install writes, and where its disk-backed pipeline state sits relative to the Living Docs bundle.
status: Accepted
tags: [gsd-path, installation, runtimes]
timestamp: 2026-12-29T00:00:00Z
---

# 0004. GSD Path install and pipeline survey

## Question

What is GSD Path, how does its installer work per host (the GSD Core install
guide pattern, applied by analogy), what does a project-local install write,
and where does its disk-backed state sit relative to this template's
decision memory? Feeds
[ADR 0004](../adr/0004-adopt-gsd-path-atlas-and-browser-pinned-and-bootstrap-installed.md)
and [issue 0004](../issues/0004-adopt-gsd-path-atlas-and-browser-pinned-and-bootstrap-installed.md).

## Method

On 2026-12-29: read the upstream README and install sections in full; cloned
tag `v1.7.1` (commit `e0ec74b5ea30b6c8e6d4106db377dbf23e05c3d9`); checked npm
metadata; ran `--dry-run`, a real project-local Claude install, and the
installer's doctor command in an isolated copy of this template (Node
v22.22.3, Python 3.11.2), inspecting the written tree afterwards.

## Findings

| Finding | Evidence | Confidence |
|---|---|---|
| GSD Path is a disk-backed pipeline taking an idea to shipped code through gated phases (inspect, define, research, decide, roadmap, plan, build, ship), every handoff written to its project state dir so any session can resume from disk alone; single milestone or multi-milestone program with charter, roadmap and parallel next-milestone lookahead. MIT; npm `@opengsd/gsd-path` v1.7.1 (2026-10-31). | Upstream README, opening sections; npm metadata | high |
| Install follows the same official-installer pattern ratified for GSD Core: host flags, `--local` project scope, `--all`, `--project` for contracts, `--update`, `--uninstall` and `--doctor`, all with dry-run previews. The installer writes skills, not the host itself; sessions restart to discover them. | Upstream README, "Install from npm"; trial dry-run | high |
| Prerequisites are light: Node >= 18.17 for the installer and Python >= 3.9 for project contracts/pipeline helpers (the daemon and helpers are Python; the installer is Node). A git repository is required; PR shipping also needs an authenticated gh. | Upstream README prerequisites; daemon pyproject requires-python | high |
| A project-local Claude install writes 16 skills (550 files, ~18 MB) into the project runtime skills dir, with a VERSION file carrying the pin; the doctor command reports the host Healthy at the pin version. No pipeline state or AGENTS.md block is created by a skills-only install. | Trial install + doctor, exit 0 | high |
| Pipeline state is created by pipeline runs, not by the installer: handoffs persist under the `.project/` state dir (plain-text mention; generated and gitignored in this template). Project contracts additionally add a marked block to the repo AGENTS.md and a git attributes rule for state files. | Upstream README (state dir, contracts); trial tree | medium |
| Host trust varies by release and is explicitly tracked upstream: only listed hosts carry live-milestone proof per release, guard tiers differ (fail-closed native guard only on some hosts, Git hooks elsewhere), and excluded hosts are not passes. | Upstream README host-trust paragraphs | high |
| Codex-local skills would land in the shared `.agents/skills` root — the same directory this template uses as its canonical Living Docs corpus home (ADR 0001). Names are namespaced (`gsd-path*`, `path`), so coexistence is by naming, but generated files there must be gitignored. | Doctor output (codex skills root); trial | medium |
| A desktop/monitor daemon exists (Python daemon package) but is separate from the skills installer and out of template scope. | Upstream docs map; daemon pyproject | medium |

## Implications

GSD Path joins through `scripts/bootstrap-gsd.sh` section 3: pinned official
installer, project-local Claude skills by default, VERSION-file verification.
Its disk state is execution pipeline memory — valuable, but the Living Docs
bundle remains the decision memory (ADR 0004 boundary), so Path state is
gitignored scratch in this template.

## Open Questions

- A live pipeline run inside a real host session (idea to first gate) is not
  exercisable from this sandbox; host trust proof must be re-read on every
  pin bump (see the host matrix upstream).
- Whether a product repo should track Path state markdown in git is a
  per-project choice this template deliberately does not make.

# References

[1] [GSD Path — open-gsd/gsd-path](https://github.com/open-gsd/gsd-path). Available at: https://github.com/open-gsd/gsd-path. Accessed on: 2026-12-29.
[2] [@opengsd/gsd-path on npm](https://www.npmjs.com/package/@opengsd/gsd-path). Available at: https://www.npmjs.com/package/@opengsd/gsd-path. Accessed on: 2026-12-29.
[3] [Install GSD Core on your runtime (installer pattern by analogy)](https://raw.githubusercontent.com/open-gsd/gsd-core/next/docs/how-to/install-on-your-runtime.md). Available at: https://raw.githubusercontent.com/open-gsd/gsd-core/next/docs/how-to/install-on-your-runtime.md. Accessed on: 2026-12-29.

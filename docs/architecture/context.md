---
type: Architecture View
title: System context
description: How the agent, skills, hooks, docs bundle, bootstrap, and CI fit together in this template.
kind: component
timestamp: 2026-12-29T00:00:00Z
---

# System context

What talks to what in the template's development environment. Consult this
when adding a harness, a hook, a script, or a CI step. Hand-maintained view
(not CLI-spliced): update it in the same change as any structural move.

```mermaid
flowchart LR
    subgraph Authoring["Authoring session"]
        Agent["Agent harness<br/>(Arena, Claude Code, Codex, …)"]
        Rules["AGENTS.md<br/>(hard rules)"]
        Skills[".agents/skills/<br/>(living-docs corpus)"]
        Bundle["docs/ bundle<br/>records + indexes"]
        Hook[".githooks/pre-commit<br/>+ session hooks"]
        GSDCore["GSD Core<br/>(project-local, pinned)"]
        GSDPi["GSD Pi<br/>(pinned agent binary)"]
        GSDState["GSD workflow state<br/>(generated, gitignored)"]
        GSDPath["GSD Path<br/>(skills, pinned)"]
        GSDAtlas["GSD Atlas<br/>(alpha map, pinned)"]
        GSDBrowser["GSD Browser<br/>(native binary, pinned)"]
    end
    Bootstrap["scripts/bootstrap-living-docs.sh<br/>(pin: .agents/living-docs.version)"]
    BootstrapGSD["scripts/bootstrap-gsd.sh<br/>(pins: .agents/gsd-*.version)"]
    CLI["living-docs CLI<br/>(pinned binary, not committed)"]
    CI["GitHub Actions<br/>(hard gates)"]

    Agent --> Rules
    Rules --> Skills
    Agent --> Bundle
    Skills --> Bundle
    Hook -->|"living-docs check"| CLI
    Bootstrap -->|"installs pinned"| CLI
    Bootstrap -->|"re-vendors + arms"| Skills
    Bootstrap -->|"arms"| Hook
    BootstrapGSD -->|"official installer, local"| GSDCore
    BootstrapGSD -->|"npm prefix install"| GSDPi
    GSDCore -->|"execution state"| GSDState
    GSDPi -->|"execution state"| GSDState
    BootstrapGSD -->|"official installer, local"| GSDPath
    BootstrapGSD -->|"prefix install + init"| GSDAtlas
    BootstrapGSD -->|"npm, native binary"| GSDBrowser
    GSDPath -->|"pipeline state"| GSDState
    GSDAtlas -->|"answers citing"| Bundle
    CLI -->|"validates"| Bundle
    CI -->|"installs + checks"| CLI
    CI -->|"smoke-verifies pins"| BootstrapGSD
```

The agent reads its rules from `AGENTS.md`, loads the discipline from the
vendored skills, and records work in the bundle. The CLI validates the
bundle; the bootstrap installs the CLI from the pin and arms the hooks; CI
repeats the install and check as the hard gate. Placement and enforcement
rationale: [ADR 0001](../adr/0001-adopt-living-docs-under-agents-skills.md),
[ADR 0002](../adr/0002-fail-open-precommit-and-advisory-fallback-checker.md).

GSD joins as pinned execution tooling: the GSD bootstrap installs GSD Core
into the runtime (project-local) and GSD Pi as a prefix binary, both
regenerated from their pin files; their workflow state is generated and
gitignored, and the bundle above remains the only decision memory. The
one-authority-per-state-directory rule and rationale:
[ADR 0003](../adr/0003-adopt-gsd-core-and-gsd-pi-pinned-and-bootstrap-installed.md).

The same bootstrap installs GSD Path skills project-locally, registers the
alpha GSD Atlas map (a derived index that cites code and ADRs), and fetches
the native GSD Browser binary — all pinned, all regenerable, none of their
state tracked here. Rationale:
[ADR 0004](../adr/0004-adopt-gsd-path-atlas-and-browser-pinned-and-bootstrap-installed.md).

The five compose as one sequential activity loop — see the
[GSD stack flow](gsd-stack.md) view.

## Drift instrument

Drift caught by: `living-docs check docs` (pre-commit locally when the
binary exists, CI always) for bundle invariants; this view by the
no-structural-change-without-its-doc rule — any move of skills, hooks, or
scripts updates this diagram in the same change.

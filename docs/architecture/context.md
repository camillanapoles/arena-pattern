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
    end
    Bootstrap["scripts/bootstrap-living-docs.sh<br/>(pin: .agents/living-docs.version)"]
    CLI["living-docs CLI<br/>(pinned binary, not committed)"]
    CI["GitHub Actions<br/>(hard gate)"]

    Agent --> Rules
    Rules --> Skills
    Agent --> Bundle
    Skills --> Bundle
    Hook -->|"living-docs check"| CLI
    Bootstrap -->|"installs pinned"| CLI
    Bootstrap -->|"re-vendors + arms"| Skills
    Bootstrap -->|"arms"| Hook
    CLI -->|"validates"| Bundle
    CI -->|"installs + checks"| CLI
```

The agent reads its rules from `AGENTS.md`, loads the discipline from the
vendored skills, and records work in the bundle. The CLI validates the
bundle; the bootstrap installs the CLI from the pin and arms the hooks; CI
repeats the install and check as the hard gate. Placement and enforcement
rationale: [ADR 0001](../adr/0001-adopt-living-docs-under-agents-skills.md),
[ADR 0002](../adr/0002-fail-open-precommit-and-advisory-fallback-checker.md).

## Drift instrument

Drift caught by: `living-docs check docs` (pre-commit locally when the
binary exists, CI always) for bundle invariants; this view by the
no-structural-change-without-its-doc rule — any move of skills, hooks, or
scripts updates this diagram in the same change.

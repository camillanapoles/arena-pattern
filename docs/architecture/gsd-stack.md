---
type: Architecture View
title: GSD stack sequential flow
description: How the five pinned GSD projects compose into one activity loop — Atlas orients, Path governs, Core executes, Pi runs standalone, Browser verifies — closed by the Living Docs bundle.
kind: component
timestamp: 2026-12-29T00:00:00Z
---

# GSD stack sequential flow

The five pinned tools as one loop. Consult this when choosing which tool
an activity needs next. Decision:
[ADR 0005](../adr/0005-compose-the-five-gsd-projects-sequentially-and-govern-continuous-use.md);
evidence:
[research 0007](../research/0007-gsd-five-project-functional-map-and-sequential-workflow.md).
Hand-maintained view: update it in the same change as any sequence move.

```mermaid
flowchart LR
    Atlas["1 · GSD Atlas<br/>orient — cited map<br/>(alpha, derived index)"]
    Path["2 · GSD Path<br/>govern — gated pipeline<br/>(resumable state)"]
    Core["3 · GSD Core<br/>execute — phase loop<br/>(default harness)"]
    Pi["4 · GSD Pi<br/>standalone sessions<br/>(local-first agent)"]
    Browser["5 · GSD Browser<br/>verify — CDP evidence<br/>(native binary)"]
    Bundle["Living Docs bundle<br/>docs/ — decisions + evidence<br/>(sole memory)"]
    Atlas -->|"where/what/impact<br/>before touching code"| Path
    Path -->|"approved milestone"| Core
    Core -->|"session rounds"| Pi
    Pi -->|"UI-affecting change"| Browser
    Browser -->|"screenshots + flows<br/>as gate evidence"| Path
    Path -->|"close-out records"| Bundle
    Core -->|"decisions"| Bundle
    Bundle -->|"rules for next activity"| Atlas
```

## Reading the loop

- **Atlas first, always available, never authoritative:** answers where
  things are and what depends on them, citing code and ADRs. Its index is
  regenerable; the bundle it cites stays the memory.
- **Path only when milestone-shaped:** idea→spec→plan→build→ship gates.
  Trivial fixes may skip it — with the reason recorded in the issue.
- **Core is the default executor; Pi is the alternative session runner.**
  Never both on one state directory; commit before switching (one
  authority per state dir, ADR 0003).
- **Browser closes UI-affecting work with evidence**, which re-enters
  Path's gate (or Core's verify) instead of living in chat logs.

## Authority per stage

| Stage | Owns (state) | Never owns |
|---|---|---|
| Atlas | derived index in user dirs | decisions, tracked state |
| Path | pipeline scratch in .project/ (gitignored) | durable decisions |
| Core | modeled markdown workflow state | the bundle's records |
| Pi | SQLite state in .gsd/ (gitignored) | the bundle's records |
| Browser | nothing (stateless binary) | state of any kind |
| Bundle (`docs/`) | every durable decision and evidence link | — |

Pins and install truth live in `.agents/gsd-{core,pi,path,atlas,browser}.version`
and `scripts/verify-gsd.sh`; `main` tracks only that replication pattern —
installs are on demand per project (ADR 0005).

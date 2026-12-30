---
type: Architecture View
title: PR automation flow
description: Plan, lego blocks, sha256 cache lock, single-comment gate, and opt-in automerge — how PRs are monitored, tested, evaluated, and merged in this template.
kind: component
timestamp: 2026-12-29T00:00:00Z
---

# PR automation flow

How a pull request moves from change to merge. Decision:
[ADR 0006](../adr/0006-lego-block-pr-automation-with-sha256-cache-and-opt-in-automerge.md);
evidence:
[research 0008](../research/0008-pr-automation-lego-blocks-and-sha256-cache-survey.md).
Hand-maintained view: update it in the same change as any pipeline move.

```mermaid
flowchart LR
    PR["Pull request<br/>(opened / sync / labeled)"]
    Plan["plan<br/>changed-only matrix<br/>(diff base..head)"]
    LD["block-living-docs<br/>job: check"]
    GSD["block-gsd-pins<br/>job: verify"]
    Cache["sha256 cache blocks<br/>keyed by input hashes<br/>(saved from green runs)"]
    Gate["gate<br/>one verdict comment<br/>(updated in place)"]
    Auto["automerge<br/>label opt-in only"]
    Main["main (clean)<br/>pins · scripts · tags"]
    PR --> Plan
    Plan -->|"docs/corpus/hooks<br/>inputs changed"| LD
    Plan -->|"gsd pins/scripts<br/>inputs changed"| GSD
    Plan -->|"workflow files<br/>changed"| LD
    Plan -->|"workflow files<br/>changed"| GSD
    Cache -->|"restore +<br/>re-verify vs pin"| LD
    Cache -->|"restore +<br/>re-verify vs pin"| GSD
    LD --> Gate
    GSD --> Gate
    Gate -->|"green + label<br/>automerge"| Auto
    Auto -->|"merge commit"| Main
    Main -->|"green push runs<br/>build blocks"| Cache
```

## Reading the flow

- **Plan decides, blocks execute.** A block whose inputs did not change
  is `skipped` (noted as such in the gate comment); workflow-file changes
  run both blocks; an unclassified change still meets the cheap
  living-docs floor.
- **Cache is a lockbox, not a shortcut around verification.** Keys hash
  the exact inputs (pin files, bootstrap scripts); saves require a green
  run, so trusted blocks trace to green `main`; every restore is
  re-verified against its pin before use.
- **One verdict surface.** The gate job maintains a single PR comment
  (marker-keyed, updated in place) with per-block decisions, results,
  and the lib tags under test — the monitoring loop for the PR.
- **Automerge is granted per PR** by the `automerge` label on same-repo,
  non-draft PRs; it merge-commits only after a green gate. Bot merges do
  not retrigger push CI (GitHub token limitation) — the gate already
  proved the content; the next natural push rebuilds `main` blocks.
- **Lib tags** (`lib/<name>@<version>`, annotated, on `main`) name each
  block composition; the gate comment cites them per run.

Push-to-main callers (`living-docs.yml`, `gsd.yml`) run both blocks on
every `main` push, preserving the long-standing `check`/`verify` names
and continually refreshing the trusted block pool.

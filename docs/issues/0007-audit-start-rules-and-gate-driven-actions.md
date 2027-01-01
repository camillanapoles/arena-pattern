---
type: Issue
title: Audit start rules and gate-driven actions, close the ritual gap
description: Validate that session-start rules and GitHub Actions are present and automatic gate-driven, exercising the GSD stack, and close any gap found in the ritual.
owner: arena-pattern maintainers
status: closed
labels: [automation, governance]
timestamp: 2026-12-29T00:00:00Z
---

## Audit start rules and gate-driven actions, close the ritual gap

The maintainer directed continued use of the GSD stack and validation
that the start rules and the actions are present and automatic
gate-driven. Evidence:
[research 0009](../research/0009-start-rules-and-gate-driven-actions-audit.md);
decisions in force: ADR 0005 (continuous use), ADR 0006 (gate pipeline).

### Scope

- Included: item-by-item presence audit of the ritual, hard rules, and
  hook arming; structural parse of all five workflows; live stack
  exercise (dry-run, full bootstrap, six-library matrix, fallback check);
  closure of the one gap found (ritual lacked the hooks-arming and
  verify-matrix steps).
- Explicitly kept out: new machinery (none needed), branch-protection
  settings (documented manual step), pin changes.

### Decision

Made mid-work, recorded the moment it was taken:

- **Close the gap in the ritual, not in a new document** — step 5 now
  arms hooks and runs the verify matrix at session start, importing the
  existing rule-5 substance into the one section every session reads
  first. No new ADR: this implements ADR 0005/0006 as already decided.

### Acceptance

- A1 — Audit evidence on record: research 0009 tables every start rule
  and the gate-driven job graph with command-level proof. Proof: note
  landed; fallback check green locally.
- A2 — Gap closed: `AGENTS.md` ritual step 5 present (hooksPath check +
  verify matrix). Proof: presence re-check after edit.
- A3 — Stack running: bootstrap exit 0 and matrix at pins (Browser and
  Living Docs binary in their documented sandbox states). Proof: run
  logs on this change.
- A4 — This PR merges through the gate it audits (label opt-in applied
  after creation; bot merge). Proof: PR merged by `app/github-actions`.

### Plan

Approach (unsliced): sync dev branch → presence audit → workflow parse →
stack exercise → ritual step 5 → research/issue records → validate →
commit → PR → automerge label → watch bot merge.

S1: ritual step 5 + research 0009 + issue 0007 + indexes | files: `AGENTS.md`, `docs/` | after: A1, A2
S2: PR through the gate with automerge proof | files: (remote) | after: A3, A4

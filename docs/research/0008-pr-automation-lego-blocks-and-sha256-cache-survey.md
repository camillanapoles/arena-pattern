---
type: Research
title: PR automation with lego blocks and sha256 cache survey
description: Baseline audit of the two always-run workflows and design evidence for the modular plan-to-gate pipeline — changed-only block matrix, sha256-keyed reusable blocks built from green main, single-comment verdict, and opt-in automerge.
status: Accepted
tags: [automation, ci, governance]
timestamp: 2026-12-29T00:00:00Z
---

# 0008. PR automation with lego blocks and sha256 cache survey

## Question

What did PR verification look like before this change, what does the
maintainer's directed pipeline require (plan over only what changed →
gate with one verdict comment → opt-in automerge; sha256 cache of inputs;
green-main block lock; lib tags), and what risks shape the design? Feeds
[ADR 0006](../adr/0006-lego-block-pr-automation-with-sha256-cache-and-opt-in-automerge.md)
and [issue 0006](../issues/0006-lego-block-pr-automation-with-sha256-cache-and-opt-in-automerge.md).

## Method

On 2026-12-29: audited both pre-existing workflows (`living-docs`, eight
seconds typical; `gsd-pins`, ~37s) — they ran unconditionally on every
push and PR, one included the full doc check, the other five npm installs;
measured the dev-environment install matrix across both libraries
(Living Docs binary absent under sandbox egress, five GSD tools present
at pins, Browser wrapper-only); checked the remote tag/label surface
(no lib tags, no automerge label existed).

## Findings

| Finding | Evidence | Confidence |
|---|---|---|
| Baseline: two monolithic workflows, always-on. Every PR paid both costs regardless of what changed; a docs-only PR still ran five npm installs, a scripts-only PR still ran the full doc gate uncached. Results appeared as raw job logs — no single verdict surface. | Workflow audit, 2026-12-29 | high |
| The expensive inputs are few and content-addressable: five GSD pins + two bootstrap scripts, one npm cache, three installable prefixes; the Living Docs binary asset. All are perfect sha256-cache blocks — identical inputs imply identical blocks. | Bootstrap/pin inventory | high |
| Cache trust needs a lock rule: a block restored from cache must still be verified against its pin (the Atlas `--version` format trap, research 0005), and blocks should only enter the trusted pool from green runs — mechanically, saves gated on success and restore-keys rooted in the green-main keyspace. | CI history; actions/cache semantics | high |
| GitHub limitation shaping automerge: events created by `GITHUB_TOKEN` do not trigger further workflow runs, so a bot-merged commit may not re-trigger push-to-main CI until the next natural push. The gate-before-merge design makes this safe (the merged content already passed), but it must be documented, not discovered. | GitHub Actions documented behavior | high |
| Skipped reusable-workflow jobs report `skipped`, which a downstream gate must treat as pass-with-note, never as failure — otherwise the changed-only matrix would punish untouched areas. Conversely any `failure`/`cancelled` in a needed block must redden the single gate verdict. | Workflow semantics; gate design | high |
| Library identity on the remote was implicit: pins lived only as files. Explicit mutable-friendly tags (`lib/<name>@<version>`) pointing at the `main` commit carrying those pins make each block's provenance addressable and reusable by consumers. Six tags created at the phase-4 `main` tip. | `git tag -l` after push, 2026-12-29 | high |
| Symmetry gap found while auditing: `main` already carries the Living Docs library in the same pattern as GSD (pin `.agents/living-docs.version`, `scripts/bootstrap-living-docs.sh`, vendored corpus, hooks), but the verify matrix covered only the five GSD tools. Baseline row added: binary MISSING here (egress), proven in CI. | Matrix run, 2026-12-29 | high |

## Troubleshoot logged

- Symptom: the first `pr-gate` run failed the living-docs block in 5s.
  Cause (two bundled violations only the real binary gate catches — the
  advisory fallback checker passed): research 0008's description carried
  an unquoted `: ` that broke its YAML frontmatter parse, and research
  0007 still backticked a generated skills tree path that does not exist
  in a fresh checkout (PATH-MISSING). Fix: punctuation corrected, path
  de-backticked. Lesson recorded: the plan-gated block earns its keep on
  first contact — infra changes are exactly when full verification must
  run, and this PR touches workflows, so both blocks ran.

- Symptom: after the first green gate, the labeled rerun failed the
  living-docs block with exit 127. Cause: on a cache hit the binary was
  restored under the runner temp dir, but the install step that copies it
  onto `~/.local/bin` only ran on a miss — so `living-docs` was not on
  PATH. Fix: a materialize step copies the cached binary into place on
  hits. Lesson recorded: every cache-hit path needs its own end-to-end
  exercise; a restore is not an install. Note the safety held meanwhile:
  the red gate correctly kept `automerge` skipped.

## Implications

Shape adopted in
[ADR 0006](../adr/0006-lego-block-pr-automation-with-sha256-cache-and-opt-in-automerge.md):
two reusable blocks (`block-living-docs`, `block-gsd-pins`), a `pr-gate`
workflow (plan → conditional blocks → one-comment verdict → opt-in
automerge), push-to-main callers preserving the existing check names,
sha256-keyed caches with verify-after-restore and green-only saves, and
`lib/*@*` tags as block provenance. End-to-end proof is this change's own
PR: first pass unlabelled (gate comment), then the `automerge` label.

## Open Questions

- Branch protection requiring the `gate` check is a repo setting, not
  code; documented in README as the one manual step to harden the gate.
- CodeRabbit remains advisory/non-blocking in runs so far; revisit if it
  should join the gate matrix.

# References

[1] [GitHub Actions — workflow event triggers and GITHUB_TOKEN limits](https://docs.github.com/en/actions/security-for-github-actions/security-guides/automatic-token-authentication). Available at: https://docs.github.com/en/actions/security-for-github-actions/security-guides/automatic-token-authentication. Accessed on: 2026-12-29.
[2] [actions/cache — caching dependencies](https://github.com/actions/cache). Available at: https://github.com/actions/cache. Accessed on: 2026-12-29.

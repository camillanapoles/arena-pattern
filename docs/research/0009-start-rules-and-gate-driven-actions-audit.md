---
type: Research
title: Start-rules and gate-driven actions audit
description: Evidence that the session-start rules and the GitHub Actions pipeline are present and automatic — ritual and hooks coverage checked item by item, workflow structure parsed, and one ritual gap found and closed.
status: Accepted
tags: [automation, ci, governance]
timestamp: 2026-12-29T00:00:00Z
---

# 0009. Start-rules and gate-driven actions audit

## Question

Are the session-start rules (ritual, hooks, hard rules) actually present
in `AGENTS.md` and on disk, are the GitHub Actions automatic and
gate-driven end to end, and does the GSD stack run continuously from
them? Feeds [issue 0007](../issues/0007-audit-start-rules-and-gate-driven-actions.md).

## Method

On 2026-12-29, in the dev environment: parsed the session-start ritual
and rule sections of `AGENTS.md` searching for each required element;
checked the hook files and the armed `core.hooksPath` value; parsed all
five workflow files structurally (triggers, job graph, conditions,
permissions) instead of trusting prose; exercised the stack for real —
bootstrap dry-run, full bootstrap install, pin-vs-installed matrix for
all six libraries, and the advisory bundle fallback check.

## Findings

| Finding | Evidence | Confidence |
|---|---|---|
| Ritual core present — constitution first, compiled records read, links-to and impact checks before editing records or code, skill loaded before authoring. | `AGENTS.md` Session start ritual steps 1–4, present verbatim | high |
| Two gaps inside the ritual itself — it never told a fresh session to arm hooks (`core.hooksPath`) or run the pin-vs-installed matrix, although both rules existed later in the file (GSD continuous rule 5; hard-rules bootstrap item). A session that read only the ritual could start unverified. Closed in this change with ritual step 5. | Automated presence check, before vs after | high |
| Hooks present and armable — the pre-commit hook and both living-docs session hooks exist in tree; a fresh clone has `core.hooksPath` unset until the Living Docs bootstrap runs (observed in this environment, then armed). The ritual now names that check explicitly. | File listing; `git config core.hooksPath` before/after | high |
| Actions are automatic and gate-driven by construction — `pr-gate` fires on opened/synchronize/reopened/labeled with per-PR concurrency cancellation; `plan` computes the changed-only matrix; each block job is conditional on plan outputs and `needs` the plan; `gate` runs `always()` over all three and owns the single verdict comment; `automerge` needs the gate and is conditioned on label opt-in, same-repo, and non-draft, with least-privilege permissions scoped per job. No human step exists between push and verdict. | Structural parse of all five workflows, 2026-12-29 | high |
| Push-to-main path preserved — the two long-standing workflows are thin callers of the same blocks on every `main` push, keeping the `check` and `verify` job names and rebuilding the trusted cache blocks from green runs. | Caller workflows parse; phase-6 runs | high |
| Stack exercised continuously from the audited rules — full bootstrap exit 0; matrix shows Core, Pi, Path, Atlas installed at pins, Browser DEGRADED only by sandbox egress (wrapper allowed by env for the local read), Living Docs binary MISSING only by the same egress class; both states are the documented CI-proven channels. | Bootstrap log; verify matrix, 2026-12-29 | high |

## Troubleshoot logged

- Symptom: on PR #7 the `automerge` job skipped across four consecutive
  runs (labeled and synchronize events alike) although every condition
  input verified correct — draft false, same-repo head, and the
  `automerge` label present (confirmed via the pulls API, and in-run via
  a temporary debug line in the gate comment printing the payload). The
  fifth run (a fresh synchronize push) evaluated the same unchanged
  condition true and merged by bot. Root cause not isolated; event
  payload label staleness after a rapid label remove/re-add sequence is
  the leading suspect. Practical rule recorded: if `automerge` skips
  with the label verifiably present, push any new commit to re-evaluate
  with a fresh payload — never merge around the gate by hand. The debug
  line was diagnostic scaffolding and removed in the same follow-up.

- Symptom: when a `labeled` run superseded the `opened` run on PR #8,
  concurrency cancelled the older run, yet its gate job (`always()`)
  still executed and posted a FAIL verdict before dying, flickering the
  single comment red until the surviving run rewrote it green. Fix:
  the gate now stands down when the plan itself was cancelled — the
  surviving run owns the comment. Lesson recorded: `always()` verdict
  jobs must distinguish "cancelled because superseded" from "failed".

## Implications

Start rules and actions need no new machinery — only the ritual step
closure. The audit also sets the pattern for future drift checks:
presence assertions over `AGENTS.md` plus structural workflow parses,
re-runnable in minutes. The one remaining manual hardening step stays
branch protection requiring the `gate` check (repo setting, README).

## Open Questions

- Should the ritual presence assertions become a tiny CI block of their
  own? Cheap to add later if `AGENTS.md` grows; today the living-docs
  gate plus this audit cadence suffice.

# References

[1] [GitHub Actions — workflow triggers and reusable workflows](https://docs.github.com/en/actions/using-workflows/reusing-workflows). Available at: https://docs.github.com/en/actions/using-workflows/reusing-workflows. Accessed on: 2026-12-29.

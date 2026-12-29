---
type: ADR
title: Fail-open pre-commit gate with an advisory fallback checker
description: Keep the upstream fail-open local doc-gate, gate hard in CI, and cover binary-less environments with an explicitly advisory subset checker.
owner: arena-pattern maintainers
status: Accepted
tags: [ci, governance, hooks]
timestamp: 2026-12-29T00:00:00Z
---

# 0002. Fail-open pre-commit gate with an advisory fallback checker

## Context

Living Docs enforcement has two halves: a session/commit-time hook in the
authoring environment, and the deterministic `living-docs check` gate. The
upstream pre-commit hook is deliberately **fail-open**: when no `living-docs`
binary is resolvable it prints a skip notice and exits 0, leaving the hard
gate to CI ([research 0001](../research/0001-living-docs-upstream-install-survey.md)).

The bootstrap of this template exercised the failure mode directly: in the
Arena sandbox the release-asset host is unreachable and no Rust toolchain
exists, so the binary could not be installed by any upstream channel
([research 0001](../research/0001-living-docs-upstream-install-survey.md)).
A hard-blocking hook would then deadlock *every* commit in exactly the
environments where recording decisions matters most — including the commit
that first records the governance itself. At the same time, a binary-less
environment still benefits from *some* mechanical signal (orphan files,
broken links, unfilled placeholders) rather than none.

## Decision

We will keep enforcement binary-optional locally and binary-mandatory in CI:

- **Vendor the upstream pre-commit hook verbatim** at `.githooks/pre-commit`
  (fail-open without a binary; full-bundle verdict plus advisories with one).
  It is never bypassed with `--no-verify` as a routine — the hook's own
  contract forbids it, and a skipped gate is invisible debt.
- **Add `scripts/check-bundle-fallback.py`**, a dependency-free Python
  checker covering only the mechanical subset it can state honestly:
  OKF frontmatter presence (`type`/`title`/`description`, no placeholders),
  index coverage/reachability from `docs/index.md`, relative-link resolution,
  and duplicate record numbers. Its output is **advisory**: it never claims
  parity with `living-docs check`, which remains the sole authority on
  bundle validity.
- **CI is the hard gate.** `.github/workflows/living-docs.yml` installs the
  pinned binary (pin read from `.agents/living-docs.version`) and runs the
  full `living-docs check docs`; the fallback checker also runs there first,
  for legible failures.

**Rejected alternatives:**

- *Hard-block commits when the binary is missing* — deadlocks bootstrap in
  restricted environments; the failure observed in
  [research 0001](../research/0001-living-docs-upstream-install-survey.md) is
  the counterexample.
- *Routine `--no-verify`* — bypasses the gate even when the binary exists;
  converts an explicit, CI-visible skip into silent drift.
- *Claiming fallback/canonical parity* — two homes for "what is a valid
  record" is itself the drift anti-pattern this template exists to prevent.
  The fallback checker states its subset in its header and defers to the CLI.
- *Installing the binary from inside the hook* — network operations at
  commit time are slow, flaky, and mutate the machine as a side effect of
  version control; installation belongs to the explicit bootstrap step.

## Consequences

**Easier / gained:**

- Commits work everywhere; missing-binary environments get a clear skip
  notice locally and a full check in CI.
- Binary-less sessions still catch orphan records, dead links, and leftover
  template placeholders before they rot.

**Harder / accepted trade-offs:**

- Local and CI verdicts can differ until the binary is installed; the
  bootstrap script closes this by installing the pinned binary and running
  the real check as its last step.
- The fallback checker is one more file to keep honest; its scope is kept to
  facts that cannot drift from the CLI's semantics (paths, presence, links).

**Follow-ups:**

- If the fallback checker's subset ever disagrees with `living-docs check`
  on a real bundle, fix the checker in the same change and note it in the
  active issue — never let the advisory quietly become a second authority.

## Verification

**Implementation impact:** `.githooks/pre-commit`,
`scripts/check-bundle-fallback.py`, `.github/workflows/living-docs.yml`,
`scripts/bootstrap-living-docs.sh`.

**Verification criteria:**

- With no binary on `PATH`: `.githooks/pre-commit` exits 0 and prints the
  upstream skip notice.
- `python3 scripts/check-bundle-fallback.py docs` exits 0 on this bundle and
  exits 1 on a seeded violation (orphan file, broken link, placeholder).
- CI installs the pinned binary and `living-docs check docs` must pass;
  fitness function: `.github/workflows/living-docs.yml`.

# References

[1] [Living Docs — hooks and the pre-commit doc-gate](https://github.com/ejklock/living-docs-skill). Available at: https://github.com/ejklock/living-docs-skill. Accessed on: 2026-12-29.

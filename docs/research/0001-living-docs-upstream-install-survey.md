---
type: Research
title: Living Docs upstream install survey and sandbox constraints
description: How upstream living-docs installs skills and hooks, and why the binary could not be installed in the Arena sandbox.
status: Accepted
tags: [installation, living-docs, sandbox]
timestamp: 2026-12-29T00:00:00Z
---

# 0001. Living Docs upstream install survey and sandbox constraints

## Question

What does upstream Living Docs actually install for skills and hooks, where,
and which of its installation channels work inside the Arena sandbox — so the
template can place the skill correctly (`.agents` plural vs singular) and
record a replication method that works in restricted environments? This note
motivates [ADR 0001](../adr/0001-adopt-living-docs-under-agents-skills.md) and
[ADR 0002](../adr/0002-fail-open-precommit-and-advisory-fallback-checker.md).

## Method

On 2026-12-29: cloned `ejklock/living-docs-skill` at tag `v0.43.0` (commit
`07b214f410e73ba5ef33a15cf54c9e2637dcd42e`) with `git clone --depth 1`;
read `skills/*/SKILL.md`, `cli/src/skill_install.rs`, `cli/src/hooks.rs` and
its `settings.rs`/`gitattributes.rs` helpers, `skills/living-docs/hooks/*`,
the templates under `skills/living-docs/templates/`, and the worked bundle in
`examples/linkly/`; attempted the release-asset download, inspected the npm
package `@ejklock/living-docs@0.43.0` tarball, and probed the sandbox
toolchain (`cargo`, `rustc`, `node`, `python3`). Sandbox egress allows only
`github.com`, `codeload.github.com`, `api.github.com`, `registry.npmjs.org`,
and `pypi.org`.

## Findings

| Finding | Evidence | Confidence |
|---|---|---|
| A native skill install places only slim stubs on disk (`SKILL.md`, plus the OKF reference spec and the drift skill's prompt + driver script); full `rules/` and `templates/` travel inside the binary and are served by `living-docs read guide`. | `cli/src/skill_install.rs`: `is_skill_install_asset` and `SKILL_ASSET_SPECS` | high |
| Supported harnesses are `claude`, `opencode`, `codex`, `pi` with per-harness project skills directories. There is no `.agents` harness; `--dir` overrides the destination outright. No harness uses a singular `.agent/` skills dir. | `harness_paths()` in `cli/src/skill_install.rs` | high |
| `manage install hooks` materialises `.living-docs/hooks/{session-context,decision-prompt}.sh` (0755), `.githooks/pre-commit`, wires SessionStart/PostToolUse in `.claude/settings.json` with `LIVING_DOCS_BUNDLE` pinned, points `core.hooksPath` at `.githooks`, and adds `docs/**/index.md merge=union` to `.gitattributes`. | `cli/src/hooks.rs`, `hooks/settings.rs`, `hooks/gitattributes.rs` | high |
| The pre-commit doc-gate is fail-open: no resolvable binary → skip notice, exit 0; CI is the enforcing half. It also regenerates a configured HTML site and stages it. | `skills/living-docs/hooks/pre-commit`, `resolve_bin()` | high |
| `session-context.sh` always exits 0, arms `core.hooksPath` when `.githooks` exists; in plugin mode it speaks only in bundles whose root `index.md` carries `okf_version:`. | `skills/living-docs/hooks/session-context.sh` | high |
| The release-asset binary download fails in this sandbox: `github.com` redirects to `objects.githubusercontent.com`, which resets the TLS connection (not on the egress allowlist). Observed twice, 2026-12-29. | `curl` exit 35 during bootstrap | high |
| The npm package is a downloader shim: its tarball (4 files) fetches the same release asset and verifies sha256 — so it hits the same blocked host. It does, however, confirm release assets exist for `linux-x64`, `linux-arm64`, `darwin-x64`, `darwin-arm64`. | `npm pack @ejklock/living-docs@0.43.0`, `lib/asset.js` | high |
| `git clone` from `github.com` works in the sandbox; `cargo`/`rustc` are absent, so a source build of the CLI is unavailable here. | clone of tag `v0.43.0`; toolchain probe | high |
| Therefore the full corpus is obtainable offline only by vendoring `skills/` from the pinned source clone — the same folder the binary embeds (`RustEmbed` over `../skills/`). | findings above, combined | medium |
| Hand-written frontmatter failed the canonical round-trip check on the first full CI run: canonical serialization emits `tags:` **sorted alphabetically** (and indexes are compared byte-for-byte against `manage index` output). Fix: sort tags, conform indexes to generator output; the fallback checker now also asserts sorted tags. | CI run 52568767607 (4 violations, all non-canonical frontmatter); `record/canonical.rs` `push_tags` sorts | high |
| First CI run failed at the binary-install step: the workflow verified `sha256sum -c` *after* renaming the download to `living-docs`, but the `.sha256` file names the original asset (`living-docs-x86_64-unknown-linux-gnu`), so the check cannot open its file. Fix: download and verify under the original asset name, then install. The bootstrap script already did this correctly; only the workflow was wrong. | GitHub Actions run 52568596990 (install step failed; fallback step passed); fixed in the same change that adds this row | high |
| The remaining first-pass failures were canonical-form details, each fixed in place: a plain description containing a space-plus-hash parses as a YAML comment (quote it, as canonical serialization does), the issue status `done` is outside the registry vocabulary (`closed` is the terminal value), and backticked citations of upstream-only paths trip PATH-MISSING — cite only paths that exist in this repo. | CI runs 52569111257 to 52569361373 (green); `format_scalar` and `reads_back_as_text` in `record/canonical.rs` | high |

## Implications

- The template vendors the full corpus under `.agents/skills/` (plural) at the
  pinned tag and treats `.agents/living-docs.version` as the single pin home
  → [ADR 0001](../adr/0001-adopt-living-docs-under-agents-skills.md).
- Installation of the binary needs three channels (verified asset → npm shim
  → Cargo source build), all driven by the pin; none is assumed available.
- Enforcement must tolerate a missing binary locally and gate in CI, with an
  advisory subset checker for binary-less environments
  → [ADR 0002](../adr/0002-fail-open-precommit-and-advisory-fallback-checker.md).

## Open Questions

- Does the Arena agent load `.agents/skills/` natively, or only via the
  `AGENTS.md` pointer? Unverified from inside the sandbox; the template is
  safe either way because `AGENTS.md` names the files explicitly.
- Should the GSD tooling (`gsd + github workflow` in the template's origin
  note) also be vendored in a follow-up bootstrap? Deferred by
  [issue 0001](../issues/0001-bootstrap-agentic-template-with-living-docs.md).

# References

[1] [Living Docs — ejklock/living-docs-skill](https://github.com/ejklock/living-docs-skill). Available at: https://github.com/ejklock/living-docs-skill. Accessed on: 2026-12-29.
[2] [Living Docs v0.43.0 release assets](https://github.com/ejklock/living-docs-skill/releases/tag/v0.43.0). Available at: https://github.com/ejklock/living-docs-skill/releases/tag/v0.43.0. Accessed on: 2026-12-29.
[3] [@ejklock/living-docs on npm](https://www.npmjs.com/package/@ejklock/living-docs). Available at: https://www.npmjs.com/package/@ejklock/living-docs. Accessed on: 2026-12-29.

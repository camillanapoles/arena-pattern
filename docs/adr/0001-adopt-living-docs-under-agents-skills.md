---
type: ADR
title: Adopt Living Docs vendored under .agents/skills at a pinned version
description: Install the living-docs skill corpus, hooks, and pin under .agents/skills (plural) so any agent harness can load the governance discipline offline.
owner: arena-pattern maintainers
status: Accepted
tags: [agents, governance, living-docs]
timestamp: 2026-12-29T00:00:00Z
---

# 0001. Adopt Living Docs vendored under .agents/skills at a pinned version

## Context

This template must give *any* agent in a cloned project the same documentation
governance, in the same session, without per-machine setup knowledge. The
chosen discipline is Living Docs
([ejklock/living-docs-skill](https://github.com/ejklock/living-docs-skill)):
five no-drift invariants over a doc trail (constitution, ADRs, issues,
research, Mermaid views), checked by a deterministic CLI (`living-docs`).

Forces from the upstream install survey
([research 0001](../research/0001-living-docs-upstream-install-survey.md)):

- Upstream `manage install skills` targets per-harness skills directories for the
  `claude`/`opencode`/`codex`/`pi` harnesses; `--dir` overrides
  the destination. The cross-harness convention is `.agents/skills` —
  **plural**; no harness uses a singular `.agent/`.
- A native install puts only slim `SKILL.md` stubs on disk; full `rules/` and
  `templates/` travel inside the CLI binary (`read guide`). No binary → the
  discipline is invisible.
- Upstream warns it "changes constantly" and advises pinning a release tag.
- The bootstrap environment proved the binary can be unavailable where the
  template must still work (blocked asset host, no Rust toolchain).

## Decision

We will adopt Living Docs as follows:

- **Canonical placement: `.agents/skills/` (plural)**, holding the *full*
  vendored corpus of all four skills from the pinned tag (`tests/` fixtures
  excluded — dev-only, loaded by no harness). Content is byte-identical to
  what the binary embeds, so rules/templates are readable offline.
- **Single pin home: `.agents/living-docs.version`** (tag + commit; currently
  `v0.43.0`). Bootstrap and CI read it from there; nothing restates it.
- **The binary is never committed** (platform-specific, ~62 MB).
  `scripts/bootstrap-living-docs.sh` installs the pin via, in order:
  sha256-verified release asset → npm `@ejklock/living-docs` → Cargo build.
- **Hooks exactly as upstream `manage install hooks`:** `.living-docs/hooks/`,
  `.githooks/pre-commit`, SessionStart/PostToolUse in `.claude/settings.json`
  (`LIVING_DOCS_BUNDLE=docs`), `docs/**/index.md merge=union` in
  `.gitattributes`, `core.hooksPath=.githooks`.
- **Pointers, not copies, for other harnesses:** `AGENTS.md` (`CLAUDE.md` is a
  symlink to it) names the skills; native dirs are derived via
  `living-docs manage install skills --harness <h> --project` when needed.

**Rejected alternatives:**

- *`.agent/` singular* — recognised by no harness; `.agents/skills` is the
  cross-harness convention (research 0001).
- *One vendor's native skills dir only* — locks the template to one harness.
- *Slim-stub-only install* — rules exist only inside the binary; binary-less
  environments lose the discipline (the exact bootstrap failure).
- *Committing the binary* — platform-specific bloat, drifts from the pin.
- *Tracking upstream `main`* — upstream warns formats may break per release.
- *npm as a project dependency* — it is only a downloader shim for the same
  asset; a stack-agnostic template must not require Node.js.

## Consequences

**Easier / gained:**

- Any markdown-capable agent follows the discipline from `.agents/skills/`
  on disk — no binary, network, or per-harness setup.
- One pin drives bootstrap, CI, and refresh; replication is "copy the tree,
  run the bootstrap" ([issue 0001](../issues/0001-bootstrap-agentic-template-with-living-docs.md)).
- The vendored corpus is diffable against the pinned tag; drift and refresh
  are both mechanical.

**Harder / accepted trade-offs:**

- The corpus is a derived copy: refresh on pin bump via
  `bootstrap --refresh-skills`; editing it in place would fork the discipline.
- `merge=union` indexes can hold duplicate rows after a merge; `check` fails
  and one `manage index` repairs it (upstream-designed path, accepted).

**Follow-ups:**

- On pin bump: re-vendor, `living-docs manage index` per type, confirm
  `living-docs check docs` green — as a new issue, never by rewriting history.

## Verification

**Implementation impact:** `.agents/skills/`, `.agents/living-docs.version`,
`.living-docs/hooks/`, `.githooks/pre-commit`, `.claude/settings.json`,
`.gitattributes`, `scripts/bootstrap-living-docs.sh`, `AGENTS.md`.

**Verification criteria:**

- All four `SKILL.md` files exist and match the pinned tag
  (`diff -r` vs a clone of the tag, excluding `tests/`).
- `scripts/bootstrap-living-docs.sh --dry-run` prints the plan, changes nothing.
- With the binary: `living-docs check docs` exits 0 (first run may normalise
  hand-written indexes/frontmatter via `manage index`/`manage fmt` — e.g.
  canonical serialization sorts `tags:`; review any diff as formatting).
- Fitness function: `.github/workflows/living-docs.yml` fails on drift.

# References

[1] [Living Docs — ejklock/living-docs-skill](https://github.com/ejklock/living-docs-skill). Available at: https://github.com/ejklock/living-docs-skill. Accessed on: 2026-12-29.
[2] [Living Docs v0.43.0 release](https://github.com/ejklock/living-docs-skill/releases/tag/v0.43.0). Available at: https://github.com/ejklock/living-docs-skill/releases/tag/v0.43.0. Accessed on: 2026-12-29.

---
type: Issue
title: Bootstrap agentic template with Living Docs governance
description: Install the Living Docs skill, hooks, and docs bundle into this template so cloned projects inherit governed, recorded agent work.
owner: arena-pattern maintainers
status: closed
labels: [template, governance, living-docs]
blocked_by: []
timestamp: 2026-12-29T00:00:00Z
---

## Bootstrap agentic template with Living Docs governance

Stand this repository up as the reusable template for agentic development
environments: install the Living Docs skill plugin and governance hooks, and
leave a complete, indexed record of *how* — so any future project can
replicate the setup from this bundle alone. Implements the
[constitution](../constitution.md); the two expensive-to-reverse choices are
[ADR 0001](../adr/0001-adopt-living-docs-under-agents-skills.md) (placement)
and [ADR 0002](../adr/0002-fail-open-precommit-and-advisory-fallback-checker.md)
(enforcement shape), both fed by
[research 0001](../research/0001-living-docs-upstream-install-survey.md).

### Scope

- Included: vendored skills under `.agents/skills/` at the pinned tag;
  `.agents/living-docs.version` as the single pin; hook materialisation
  (`.living-docs/hooks/`, `.githooks/pre-commit`, `.claude/settings.json`,
  `.gitattributes`); the `docs/` bundle skeleton with real records for this
  bootstrap; `scripts/bootstrap-living-docs.sh` (install + refresh + verify);
  the advisory fallback checker; the CI gate workflow; `AGENTS.md` hard
  rules; this issue as the method record.
- Explicitly kept out: application scaffolding (none — stack-agnostic);
  committing the `living-docs` binary; a PRD (the need is pinned by the
  constitution + this issue; a PRD without who-asked/out-of-scope is just a
  large issue); GSD tooling (open question below).

### Decision

Choices made mid-work, recorded here the moment they were made (cheap to
reverse; the expensive ones are the two ADRs):

- **`.agents` is plural.** Verified against upstream's harness table: no
  harness uses a singular `.agent/` skills directory; the cross-harness
  convention is `.agents/skills`. → ADR 0001.
- **Vendor the full corpus, exclude upstream `tests/`.** Full `rules/` +
  `templates/` are readable offline, byte-identical to what the binary
  embeds; the 75 dev-fixture files under `skills/*/tests/` are loaded by no
  harness and are re-excluded on every refresh.
- **`CLAUDE.md` is a symlink to `AGENTS.md`** — one home for the hard rules.
  The bootstrap recreates the symlink if absent and never overwrites a
  regular file.
- **Fallback checker in dependency-free Python 3**, scoped to facts that
  cannot drift from CLI semantics (frontmatter presence, index reachability,
  link resolution, duplicate numbers, leftover placeholders). Advisory only.
  → ADR 0002.
- **Troubleshoot finding (insight):** the release-asset download fails in
  this sandbox (blocked asset host) and the npm package is a shim to the
  same asset, while `git clone` works and no Rust toolchain exists. Hence
  the three-channel binary install in the bootstrap and the vendored-source
  placement. Evidence: research 0001, Findings rows 6–9.
- **Troubleshoot (post-commit, same day):** first CI run failed installing
  the binary — the workflow ran `sha256sum -c` after renaming the download,
  but the checksum file names the original asset. Fixed by verifying under
  the asset's original name before installing; full row in
  [research 0001](../research/0001-living-docs-upstream-install-survey.md).
- **Method note (tooling troubleshoot):** never edit the same file with two
  parallel calls — the second write silently resurrects the first call's
  stale content (observed: re-sorted `tags:` reverted under a concurrent
  edit). One writer per file per turn; verify with the fallback checker.
- **Anti-patterns named and banned by this bootstrap:** tracking upstream
  `main`; committing the platform binary; hand-editing indexes as a routine
  (CLI owns them; `manage index` repairs); routine `--no-verify`;
  installing tools from inside a git hook; recording decisions only in chat.

### Acceptance

- A1 — `.agents/skills/{living-docs,living-docs-drift,okf-knowledge-format,research-artifacts}/SKILL.md`
  exist at the pin in `.agents/living-docs.version`, and `diff -r` against a
  clone of that tag (excluding `tests/`) is clean.
  Proof: `diff -r --exclude=tests <pinned-clone>/skills .agents/skills`.
- A2 — Hooks are armed: `.githooks/pre-commit` is executable and identical to
  upstream; `bootstrap` sets `core.hooksPath=.githooks`; with no binary the
  hook exits 0 with the upstream skip notice, and `session-context.sh`
  exits 0 printing the authoring contract.
  Proof: `.githooks/pre-commit; echo $?` → `0`.
- A3 — The bundle is typed and indexed: every record carries OKF
  frontmatter, every file is reachable from `docs/index.md`, no unfilled
  placeholders remain. Proof: `python3 scripts/check-bundle-fallback.py docs`
  exits 0 here; `living-docs check docs` exits 0 where the binary exists.
- A4 — Replication is a single-command method: from a fresh clone,
  `scripts/bootstrap-living-docs.sh` (see `--dry-run`) installs the pinned
  binary when possible, materialises hooks, and verifies the bundle;
  `--refresh-skills` re-vendors from the pin. Proof: bootstrap run in this
  change (binary skipped with notice in the sandbox; full path exercised by
  CI).
- A5 — The memory mandate is mapped: constitution non-negotiable →
  [context/glossary.md](../context/glossary.md) gives method, insight,
  troubleshoot, and anti-pattern a designated home in the record types.
- A6 — CI gates hard from the single pin home: `.github/workflows/living-docs.yml`
  reads `.agents/living-docs.version` and runs the real `living-docs check`.

### Plan

Approach (unsliced): clone the pinned tag → survey install mechanics
(research 0001) → vendor corpus + pin → materialise hooks verbatim →
author the bundle by hand in CLI shape (binary unavailable here; first
`manage index` run normalises) → write bootstrap, fallback checker, and CI
→ verify everything runnable without the binary → commit.

S1: skills, pin, hooks vendored | files: `.agents/`, `.living-docs/hooks/`, `.githooks/` | after: A1, A2
S2: bundle records + indexes | files: `docs/` | after: A3, A5
S3: bootstrap + fallback checker + CI + AGENTS.md/README | files: `scripts/`, `.github/`, root | after: A2, A4, A6

Open question: should GSD tooling later be vendored beside Living Docs
(same `.agents/skills/` + pin treatment)? Decide when a project actually
needs it; until then it stays out of scope per the constitution.

---
type: Context
title: Glossary
description: Terms of the template — including where memory, method, insight, troubleshooting, and anti-patterns are recorded.
tags: [context, glossary, vocabulary]
timestamp: 2026-12-29T00:00:00Z
---

# Glossary

Single home for every term the template's docs use. Domain entities of an
adopted project get their own record under `docs/context/`; this file is the
template's general vocabulary plus the knowledge-recording map below.

## Where knowledge lives (the memory map)

The template's mandate: everything an agent learns is **recorded in the repo,
in the same change, in its designated home** — never left only in chat. Each
kind of knowledge has exactly one home:

| Knowledge | Home | Recorded as |
|---|---|---|
| **Memory** (what governs us now) | The whole `docs/` bundle: constitution → PRD → ADR → issues → code, fed by research | The trail itself; read via `living-docs read records` (or the indexes) before deciding |
| **Method** (how something was done, reproducibly) | The active issue's Plan + research Method section | Steps against named versions/tools/dates, with proof commands |
| **Insight** (a choice and why) | Issue Decision section (cheap to reverse) or ADR Context/Decision (expensive) | The choice, the rejected option, and the reason — same session |
| **Troubleshoot** (a failure, diagnosed) | Research Findings row + link from the issue/ADR it unblocked | Symptom, evidence, cause, confidence — see research 0001 |
| **Anti-pattern** (a named way to fail) | ADR Rejected alternatives + constitution Non-negotiables | The banned move and the failure it caused |

## Terms

| Term | Definition |
|---|---|
| Bundle | The `docs/` tree of OKF records rooted at `docs/index.md` (carrying `okf_version: "0.1"`). |
| Record | One markdown file with OKF frontmatter answering exactly one question (see the constitution's trail). |
| Home | The single file where a fact lives; everything else links to it. "One home per fact." |
| Pin | The exact upstream version fixed in `.agents/living-docs.version` — the only place the version is stated. |
| Vendored corpus | The derived copy of the pinned upstream skills under `.agents/skills/`; refreshed from the pin, never edited in place. |
| Slim stub | Upstream's on-disk `SKILL.md` router; the full rules/templates it points to travel inside the CLI binary normally, and on disk here. |
| Doc-gate | The pre-commit hook (`.githooks/pre-commit`) running `living-docs check`; fail-open locally, hard in CI. |
| Fallback checker | `scripts/check-bundle-fallback.py` — advisory subset validation for binary-less environments; never the authority (ADR 0002). |
| Fail-open | A gate that skips with a notice (exit 0) when its tool is absent, instead of blocking — enforcement moves to CI. |

#!/usr/bin/env python3
"""report-context-health.py — advisory byte/line budget report for agent-facing
instruction files (context-health skill, ADR 0008).

Measures UTF-8 bytes and lines against the default Claude memory preset
(25,000 bytes / 200 lines per file — whichever binds first) for AGENTS.md /
CLAUDE.md, and against the 32,768-byte Codex project-chain note for context;
vendored corpora skill roots are listed for awareness. Estimates only: this
is not proof of truncation, and this report never edits anything.

Exit 0 always (report-only by design, ADR 0002 fail-open).
"""
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
CLAUDE_BYTES, CLAUDE_LINES, CODEX_BYTES = 25_000, 200, 32_768

def rows(paths, label, enforce=False):
    print(f"[{label}]" + ("  (Claude preset enforced)" if enforce else "  (awareness only — the 200-line memory cap does not apply to on-demand skills)"))
    for p in sorted(paths):
        if p.is_symlink():
            target = p.resolve()
            print(f"  {p.relative_to(ROOT)} -> {target.name} (symlink)")
            p = target
        try:
            text = p.read_bytes()
            lines = text.count(b"\n") + (0 if text.endswith(b"\n") else 1)
        except OSError as e:
            print(f"  {p.relative_to(ROOT)}: UNREADABLE ({e})"); continue
        rel = p.relative_to(ROOT)
        flag = ""
        if enforce and (len(text) > CLAUDE_BYTES or lines > CLAUDE_LINES):
            flag = "  <-- OVER Claude preset (25,000B / 200 lines)"
        print(f"  {len(text):7d} B  {lines:5d} L  {rel}{flag}")

top = [ROOT / "AGENTS.md", ROOT / "CLAUDE.md", ROOT / "docs/constitution.md"]
skills = list(ROOT.glob(".agents/skills/*/SKILL.md"))
corpus = list(ROOT.glob(".agents/agent-skills/skills/*/SKILL.md")) + \
         list(ROOT.glob(".agents/trust-skills/**/SKILL.md"))
budget_agents = (ROOT / "AGENTS.md").read_bytes()
print(f"context-health (advisory) — root instruction budgets")
rows(top, "repo root + constitution", enforce=True)
rows(skills, ".agents/skills (living-docs corpus)")
rows(corpus, "vendored corpora skills (loaded lazily, listed for awareness)")
print(f"Codex project-chain note: AGENTS.md is {len(budget_agents)} B "
      f"(limit 32,768 B incl. separators) — {'within' if len(budget_agents) < CODEX_BYTES else 'OVER'}")
print("context-health (advisory): estimates only — not proof of truncation; no files edited.")
sys.exit(0)

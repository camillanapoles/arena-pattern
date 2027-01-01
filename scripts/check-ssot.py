#!/usr/bin/env python3
"""check-ssot.py — deterministic comparator for this repo's .ssot.yaml.

Advisory companion to the ssot-check skill (ADR 0008): extracts the single
capture group from the canonical and every copy pattern and compares the
captured values exactly (named rounding transforms are NOT implemented here
on purpose — the manifest does not use them). The skill remains the auditor
for discovery and judgment; this script only guards mechanical drift in CI
and must never edit files.

Exit 0 always (report-only by design, ADR 0002 fail-open); violations are
printed as UNMATCHED/DRIFT lines for the PR gate comment. Use --strict to
exit 1 on any mismatch (local diagnosis only).
"""
import re
import sys
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
MANIFEST = ROOT / ".ssot.yaml"

facts = []           # list of dicts
cur = None
section = None       # None | 'canonical' | 'copies'
for raw in MANIFEST.read_text().splitlines():
    line = raw.rstrip()
    if not line or line.lstrip().startswith("#"):
        continue
    m = re.match(r"^  - name:\s*(\S+)", line)
    if m:
        if cur:
            facts.append(cur)
        cur = {"name": m.group(1), "copies": []}
        section = None
        continue
    if re.match(r"^    type:", line):
        continue  # comparison is capture-string based; type is doc-only here
    if re.match(r"^    canonical:", line):
        section = "canonical"; continue
    if re.match(r"^    copies:", line):
        section = "copies"; continue
    m = re.match(r"^      file:\s*(\S+)", line)
    if m and section == "canonical":
        cur["canonical_file"] = m.group(1); continue
    m = re.match(r"^      pattern:\s*'([^']*)'", line)
    if m and section == "canonical":
        cur["canonical_pattern"] = m.group(1); continue
    m = re.match(r"^      - file:\s*(\S+)", line)
    if m and section == "copies":
        cur["copies"].append({"file": m.group(1)}); continue
    m = re.match(r"^        pattern:\s*'([^']*)'", line)
    if m and section == "copies" and cur["copies"]:
        cur["copies"][-1]["pattern"] = m.group(1); continue
if cur:
    facts.append(cur)

bad = 0
for f in facts:
    print(f"fact: {f['name']}")
    try:
        ctext = (ROOT / f["canonical_file"]).read_text()
        cm = re.search(f["canonical_pattern"], ctext, re.M)
        if not cm:
            print(f"  canonical {f['canonical_file']}: pattern matched nothing -> UNVERIFIED")
            bad += 1; continue
        cval = cm.group(1)
        print(f"  canonical {f['canonical_file']}: {cval}")
    except OSError as e:
        print(f"  canonical unreadable: {e} -> UNVERIFIED")
        bad += 1; continue
    for c in f["copies"]:
        try:
            t = (ROOT / c["file"]).read_text()
            mm = re.search(c["pattern"], t, re.M)
            val = mm.group(1) if mm else None
        except OSError:
            val = None
        if val is None:
            print(f"  copy {c['file']}: pattern matched nothing -> UNVERIFIED"); bad += 1
        elif val == cval:
            print(f"  copy {c['file']}: {val} -> match")
        else:
            print(f"  copy {c['file']}: {val} -> DRIFT (canonical {cval})"); bad += 1

print(f"ssot-check (advisory): {len(facts)} fact(s), {bad} problem(s)")
sys.exit(1 if (bad and "--strict" in sys.argv[1:]) else 0)

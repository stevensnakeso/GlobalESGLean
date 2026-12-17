#!/usr/bin/env python3
"""Audit the exact, reviewed Lean theorem set and its transitive axioms."""
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
AUDIT = ROOT / "GlobalESGLean/Validation/AxiomAudit.lean"
# Keep this manifest in sync with the explicit #print axioms commands.
THEOREMS = [
    "GlobalESGLean.IndiaBRSRCore.sample_numeric_checks",
    "GlobalESGLean.IndiaBRSRCore.sample_compliance_checks",
    "GlobalESGLean.IndiaBRSRCore.sample_noncompliance_bad_energy",
    "GlobalESGLean.IndiaBRSRCore.sample_noncompliance_conflict",
    "GlobalESGLean.Validation.exact_boundary_is_valid",
    "GlobalESGLean.Validation.beyond_boundary_is_invalid",
    "GlobalESGLean.Validation.numeric_checks_of_predicates",
    "GlobalESGLean.Standards.PCAF.PartA.checkedNumeratorBounds",
    "GlobalESGLean.Standards.PCAF.PartA.checkedWeightedScore_numerator_bounds",
    "GlobalESGLean.Standards.GHGProtocol.Scope3.reportingTotal_le_inventoryGross",
    "GlobalESGLean.Standards.GHGProtocol.Scope3.reportingTotal_eq_inventoryGross",
    "GlobalESGLean.IndiaBRSRCore.numericChecks_eq_true_iff",
    "GlobalESGLean.Validation.AxiomAudit.semantic_equivalence_sample",
    "GlobalESGLean.Validation.AxiomAudit.structured_comparison_sample",
    "GlobalESGLean.Validation.AxiomAudit.qualified_implies_c7",]


def fail(message, code=2):
    print(f"ERROR: {message}", file=sys.stderr)
    raise SystemExit(code)


source = AUDIT.read_text()
for theorem in THEOREMS:
    printed_name = theorem.rsplit(".", 1)[-1]
    if not re.search(r"#print\s+axioms\s+.*" + re.escape(printed_name) + r"\s*(?:--.*)?$", source, re.M):
        fail(f"required audit theorem missing from Lean source: {theorem}")

run = subprocess.run(["lake", "env", "lean", str(AUDIT.relative_to(ROOT))], cwd=ROOT,
                     text=True, capture_output=True)
print(f"axiom audit command exit={run.returncode}")
print(run.stdout, end="")
print(run.stderr, end="", file=sys.stderr)
if run.returncode:
    fail("Lean audit source did not parse / resolve every listed theorem", run.returncode)

lines = run.stdout.splitlines()
observed = set()
for theorem in THEOREMS:
    matches = [line for line in lines if theorem in line and
               ("does not depend on any axioms" in line or "depends on axioms:" in line)]
    if len(matches) != 1:
        fail(f"expected exactly one parseable #print axioms result for {theorem}; got {len(matches)}")
    line = matches[0]
    if "depends on axioms:" in line:
        m = re.search(r"depends on axioms: \[([^]]*)\]", line)
        if not m:
            fail(f"unrecognized axiom output for {theorem}: {line}")
        observed.update(a.strip() for a in m.group(1).split(",") if a.strip())

allowed = {s.strip() for s in (ROOT / "tools/axiom_allowlist.txt").read_text().splitlines()
           if s.strip() and not s.lstrip().startswith("#")}
extra = observed - allowed
print("audited theorem list:")
for theorem in THEOREMS:
    print(f"  - {theorem}")
print("transitive axioms observed:", sorted(observed))
print("scope: named declarations listed above only; transitive dependencies are included.")
if extra:
    fail(f"unallowlisted axioms: {sorted(extra)}", 1)
print("PASS: every required theorem resolved and all transitive axioms are allowlisted")

#!/usr/bin/env python3
"""Audit the exact, reviewed Lean theorem set and transitive axioms."""
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
AUDIT = ROOT / "GlobalESGLean/Validation/AxiomAudit.lean"
# Stable check IDs are deliberately independent of theorem names and diagnostic text.
CHECKS = [
    ("ind-sample-numeric", "GlobalESGLean.IndiaBRSRCore.sample_numeric_checks"),
    ("ind-sample-compliance", "GlobalESGLean.IndiaBRSRCore.sample_compliance_checks"),
    ("ind-sample-bad-energy", "GlobalESGLean.IndiaBRSRCore.sample_noncompliance_bad_energy"),
    ("ind-sample-conflict", "GlobalESGLean.IndiaBRSRCore.sample_noncompliance_conflict"),
    ("validation-exact-boundary", "GlobalESGLean.Validation.exact_boundary_is_valid"),
    ("validation-over-boundary", "GlobalESGLean.Validation.beyond_boundary_is_invalid"),
    ("validation-numeric-predicates", "GlobalESGLean.Validation.numeric_checks_of_predicates"),
    ("pcaf-numerator-bounds", "GlobalESGLean.Standards.PCAF.PartA.checkedNumeratorBounds"),
    ("pcaf-weighted-score-bounds", "GlobalESGLean.Standards.PCAF.PartA.checkedWeightedScore_numerator_bounds"),
    ("ghg-reporting-le-inventory", "GlobalESGLean.Standards.GHGProtocol.Scope3.reportingTotal_le_inventoryGross"),
    ("ghg-reporting-eq-inventory", "GlobalESGLean.Standards.GHGProtocol.Scope3.reportingTotal_eq_inventoryGross"),
    ("india-numeric-iff", "GlobalESGLean.IndiaBRSRCore.numericChecks_eq_true_iff"),
    ("comparison-semantic-equivalence", "GlobalESGLean.Validation.AxiomAudit.semantic_equivalence_sample"),
    ("comparison-structured", "GlobalESGLean.Validation.AxiomAudit.structured_comparison_sample"),
    ("sbti-c7-qualified", "GlobalESGLean.Validation.AxiomAudit.qualified_implies_c7"),
    ("bound-reported-equity", "GlobalESGLean.Validation.BoundTheorems.reported_equity_bound"),
    ("bound-reported-plan", "GlobalESGLean.Validation.BoundTheorems.reported_plan_bound"),
    ("sbti-c6-lower", "GlobalESGLean.Validation.BoundTheorems.qualified_c6_lower"),
    ("sbti-near-coverage-bounded", "GlobalESGLean.Validation.BoundTheorems.qualified_near_coverage_bounded"),

]
THEOREMS = [theorem for _, theorem in CHECKS]


def fail(message, code=2):
    print(f"ERROR: {message}", file=sys.stderr)
    raise SystemExit(code)


def parse_axiom_output(output, theorems):
    """Return theorem->axiom set; tolerate wrapped dependency lists, fail closed."""
    observed = {}
    for theorem in theorems:
        # Lean quotes the declaration name then emits either no-axioms text or a
        # dependency list. DOTALL handles wrapped output and long declaration names.
        pattern = re.compile(r"'" + re.escape(theorem) + r"'\s+(.*?)(?=\n'[^']+'\s+(?:does not depend|depends on)|\Z)", re.S)
        matches = list(pattern.finditer(output))
        if len(matches) != 1:
            raise ValueError(f"expected exactly one parseable #print axioms result for {theorem}; got {len(matches)}")
        body = matches[0].group(1).strip()
        if "does not depend on any axioms" in body:
            observed[theorem] = set()
        elif "depends on axioms:" in body:
            m = re.search(r"depends on axioms:\s*\[(.*?)\]", body, re.S)
            if not m:
                raise ValueError(f"unrecognized axiom output for {theorem}: {body}")
            observed[theorem] = {a.strip() for a in m.group(1).split(",") if a.strip()}
        else:
            raise ValueError(f"unrecognized axiom output for {theorem}: {body}")
    return observed



def parser_regression_tests():
    """Exercise wrapped, absent, duplicated, malformed, and unapproved output."""
    theorem = "GlobalESGLean.Validation.BoundTheorems.qualified_c6_lower"
    wrapped = (f"'{theorem}' depends on axioms: [propext,\n  Quot.sound]\n")
    assert parse_axiom_output(wrapped, [theorem])[theorem] == {"propext", "Quot.sound"}
    for bad in (
        "",  # missing theorem
        wrapped + wrapped,  # duplicate theorem result
        f"'{theorem}' emitted an unfamiliar diagnostic",  # unparseable output
    ):
        try:
            parse_axiom_output(bad, [theorem])
        except ValueError:
            pass
        else:
            raise AssertionError(f"parser accepted invalid fixture: {bad!r}")
    unexpected = parse_axiom_output(f"'{theorem}' depends on axioms: [sorryAx]\n", [theorem])
    allowlisted = {"propext", "Quot.sound"}
    assert set().union(*unexpected.values()) - allowlisted == {"sorryAx"}


def main():
    parser_regression_tests()
    print("PASS: axiom parser fixtures (wrapped, missing, duplicate, malformed, unapproved)")
    source = AUDIT.read_text()

    for check_id, theorem in CHECKS:
        printed_name = theorem.rsplit(".", 1)[-1]
        if not re.search(r"#print\s+axioms\s+.*" + re.escape(printed_name) + r"\s*(?:--.*)?$", source, re.M):
            fail(f"required audit check {check_id} missing theorem: {theorem}")
    run = subprocess.run(["lake", "env", "lean", str(AUDIT.relative_to(ROOT))], cwd=ROOT,
                         text=True, capture_output=True)
    print(f"axiom audit command exit={run.returncode}")
    print(run.stdout, end="")
    print(run.stderr, end="", file=sys.stderr)
    if run.returncode:
        fail("Lean audit source did not parse / resolve every listed theorem", run.returncode)
    try:
        observed = parse_axiom_output(run.stdout, THEOREMS)
    except ValueError as exc:
        fail(str(exc))
    allowed = {s.strip() for s in (ROOT / "tools/axiom_allowlist.txt").read_text().splitlines()
               if s.strip() and not s.lstrip().startswith("#")}
    all_observed = set().union(*observed.values())
    extra = all_observed - allowed
    print("audited theorem list:")
    for check_id, theorem in CHECKS:
        print(f"  - [{check_id}] {theorem}: {sorted(observed[theorem])}")
    print("transitive axioms observed:", sorted(all_observed))
    print("scope: named declarations listed above only; transitive dependencies are included.")
    if extra:
        fail(f"unallowlisted axioms: {sorted(extra)}", 1)
    print("PASS: every required theorem resolved and all transitive axioms are allowlisted")


if __name__ == "__main__":
    main()

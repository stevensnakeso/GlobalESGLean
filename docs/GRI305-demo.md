# GRI 305 Lean 4 demo

This demo uses **GRI 305: Emissions** as a small, executable proof-of-concept. It is a formalization scaffold, not a claim that the complete GRI Standard has been encoded.

## Selected computational checks

The module [GlobalESGLean/GRI305Demo.lean](GlobalESGLean/GRI305Demo.lean) encodes six computable checks:

1. **305-1** Scope 1 quantity is present as a non-negative `Nat` in tonnes CO₂e.
2. **305-2** Scope 2 quantity is present as a non-negative `Nat` in tonnes CO₂e.
3. **305-3** Scope 3 quantity is present as a non-negative `Nat` in tonnes CO₂e.
4. **305-1/2/3** disclosed total equals Scope 1 + Scope 2 + Scope 3.
5. **305-4** revenue denominator is positive and intensity is computed as tonnes CO₂e per million revenue.
6. **305-5** achieved reduction percentage is at least the declared target percentage.

The data model fixes a calendar-year reporting period and integer units for deterministic checking:

- emissions: `Nat` tonnes CO₂ equivalent (`tCO₂e`)
- revenue: `Nat` millions of reporting currency
- percentages: `Nat` percentage points
- period: `ReportingPeriod.year`

## Results

- `compliant2024` evaluates to `true`.
- `noncompliant2024` evaluates to `false` because its disclosed total (450) does not equal 120 + 80 + 300 = 500.
- `compliant2024_is_compliant` and `noncompliant2024_is_not_compliant` are Lean theorems proved with `by decide`; the kernel checks the computations.

Run after installing Lean 4/Lake:

```bash
lake build
lake env lean Main.lean
```

## Human-audit boundary

The following are deliberately **not** inferred from numbers: organizational/operational boundaries, emission-factor selection, source-data quality, estimation methodology, denominator interpretation, base-year comparability, target scope, evidence of reductions, and assurance/auditor evidence. They are listed in `humanAuditItems` and require document review or domain-expert audit.

## Source and scope note

The demo is aligned to the subject matter of GRI 305, but it is not a substitute for the official GRI text, legal advice, or an assurance engagement. Exact reporting obligations should be checked against the applicable GRI publication and reporting context.


## Version note (2026-12-17)

This demo remains a selected, illustrative formalization. Validate the applicable GRI edition and reporting period against the official GRI source; the archive notes GRI 102: Climate Change 2025 takes effect 2027-01-01 and GRI 305 disclosures 305-1 through 305-5 are superseded then. No automatic edition-selection logic is implied by this demo.

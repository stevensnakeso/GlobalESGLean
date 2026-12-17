# India SEBI BRSR Core Lean formalization

This demo formalizes a bounded subset of India's SEBI Business Responsibility and Sustainability Report (BRSR) Core using the official source corpus:

- SEBI BRSR Core circular (12 July 2023): [`official_sources/asia-pacific/India/India_SEBI_BRSR_Core_Circular_2023.pdf`](../official_sources/asia-pacific/India/India_SEBI_BRSR_Core_Circular_2023.pdf)
- SEBI BRSR format annexure (2021): [`official_sources/asia-pacific/India/India_SEBI_BRSR_Format_2021.pdf`](../official_sources/asia-pacific/India/India_SEBI_BRSR_Format_2021.pdf)
- SEBI BRSR Core FAQ (2023): [`official_sources/asia-pacific/India_SEBI_BRSR_Core_FAQ_2023.pdf`](../official_sources/asia-pacific/India_SEBI_BRSR_Core_FAQ_2023.pdf)
- 2024 expert committee recommendations: [`official_sources/asia-pacific/India/India_SEBI_BRSR_Recommendations_2024.pdf`](../official_sources/asia-pacific/India/India_SEBI_BRSR_Recommendations_2024.pdf)

The assurance-provider subset remains in `GlobalESGLean/IndiaBRSRDemo.lean`. The quantitative demo is in `GlobalESGLean/IndiaBRSRFormalization.lean`.

## Model and units

`BRSRMetrics` captures a financial-year label and sample metrics using explicit integer units:

- Scope 1 and Scope 2 emissions: tonnes CO₂ equivalent (`tCO₂e`)
- energy: MWh
- water: kilolitres (`kL`)
- waste: metric tonnes
- revenue: INR crore
- computed emissions intensity: integer `tCO₂e / INR crore` (integer division is intentionally a simplified demo representation)

The `BRSREvidence` record represents documentary assertions and is not evidence authentication.

## Encoded checks

- renewable energy ≤ total energy
- water discharged ≤ total water
- recycled waste ≤ total waste
- revenue denominator > 0
- combined Scope 1+2 and an optional safe intensity result (`none` for zero revenue)
- selected report-level evidence flags: entity-in-scope attestation, BRSR Core reported, assurance obtained, provider independence, no recorded conflict, and methodology disclosure

This is not the full BRSR Core KPI schedule. In particular, the inequalities are data-plausibility checks for this demo, not a substitute for the exact definitions, boundary rules, evidence requirements, or reporting instructions in the applicable SEBI annexures. Eligibility and assurance phase are also not inferred from year alone.

## Machine-checked examples

`by decide` proofs in the Lean source establish:

- the illustrative FY2024 sample passes all selected checks;
- a sample with renewable energy exceeding total energy fails numeric checks;
- a sample with a recorded provider conflict fails selected checks;
- the sample Scope 1+2 intensity is 4 tCO₂e per INR crore;
- zero revenue yields `none`, not division by zero.

Run from the project root:

```bash
lake build
lake exe global_esg_lean
```

## Human audit boundary

The model explicitly lists remaining audit obligations in `humanAuditItems`: confirm the applicable phase and exact effective circulars; validate organizational reporting boundaries; verify source data, conversion factors, calculation methodology and assurance evidence; review assurance provider appointment and group-level independence; and assess qualitative disclosures and explanations. The Boolean outputs do not constitute a legal compliance opinion.


## Version note (2026-12-17)

The example uses selected 2021 BRSR-format inputs and 2023 BRSR Core-era checks, with related 2024 recommendations/industry standards listed as source context. This is not an automatic statement of current applicability: check the issuer's financial year, category, phase-in, and subsequent SEBI circulars/FAQs against the official source edition before use.

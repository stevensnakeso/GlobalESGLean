# Contributing

Contributions are welcome when their source, interpretation, and limits are reviewable. Do not add copyrighted source documents unless redistribution is authorized; see `official_sources/storage-strategy.md`.

## Proposal / rule-change template

- **Rule or source identifier:**
- **Provision location:** exact title, article/paragraph/table/page/URL and archived version; include checksum where available.
- **Interpretation choice:** explain ambiguity and why this encoding is selected; distinguish source language from interpretation.
- **Applicable period and jurisdiction:** effective dates, transition/phase-in, entities in scope, and known exclusions.
- **Inputs and units:** bounded ranges, unit, rounding, missing/zero-denominator handling.
- **Positive example:** smallest representative input that should satisfy the rule, with expected result and source evidence.
- **Negative/counterexample:** nearby input that should fail or be unavailable, with expected result.
- **Unresolved items:** source gaps, assumptions, omissions, competing interpretations, and human review required.
- **Tests:** reproducible Lake command and expected outcome.

## Two distinct review tracks

1. **Text/source review:** a reviewer checks the exact cited provision, source edition/checksum, translation where applicable, scope, effective period, and fidelity of the prose interpretation. Record unresolved legal or accounting ambiguity; Lean proof does not settle it.
2. **Lean/code review:** a separate reviewer checks types, boundedness, units, edge cases, missing values, rounding, theorem/test coverage, build reproducibility, naming, and whether code behavior matches the documented interpretation. A successful build does not verify the source interpretation.

A change is ready only when both relevant tracks have been completed or explicitly marked as outstanding with rationale. Keep demo outputs labeled as illustrative, not assurance or legal advice.

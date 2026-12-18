# Batch 02 A8 independent code review regression

Baseline: `1a779ed26ffd9df46362d7289f52423269a75884` (Lean 4.19, no Mathlib). All commands ran remotely under `/home/user/GlobalESGLean` with `PATH="$HOME/.elan/bin:$PATH"`.

## Reproduction

| Command | Exit | Result |
|---|---:|---|
| `lake env lean GlobalESGLean/Business/Regression.lean` | 0 | Baseline regression declarations compile. |
| `lake env lean tools/reviews/A8Check.lean` | 0 | Existing independent A8 checks pass. |
| `lake env lean tools/reviews/Batch02Check.lean` | 0 | New independently constructed `decide` assertions pass. |

The first attempted relative path `Business/Regression.lean` was not the source location and returned 1; rerun with the correct `GlobalESGLean/Business/Regression.lean` path exited 0. This is only a path correction, not a regression failure.

## Distinguishing cases and findings

- **P06-PAT-001/002/003:** Tested unknown facility → unresolved, explicit no-facility + not-achieved → conflict, yes + not-achieved → reported (answered), yes + unanswered → unresolved, explicit no remedy → notReported, blank remedy → unresolved. `remedyFinding` is independent of applicability and target result, so the “if any” condition is not inferred as a requirement to take action. Human evidence/sufficiency checks remain necessary.
- **P04-ENERGY-001..004:** Independently tested additive total mismatch by exactly 1 (`60` vs `10+20+29` → inconsistent), explicit zeros (accepted when the sum matches), missing component (missing), mixed MWh/GJ (incomparable), and zero denominator intensity (none). `additiveCheck` is called only on disclosed values; it has no input for disclosure selection and therefore does not declare an unselected disclosure a violation. No unit conversion is claimed.
- **P02-C6-003:** Tested missing coverage cross-product at share 3999 and 4000 against exception `false`, `true`, and `none`: below 4000 the outcomes are notApplicable / missingCoverage / applicabilityPending respectively; at 4000 all three lead to missingCoverage. Explicit `some 0` gives belowThreshold 0, distinct from `none`; 6699 is below threshold, 6700 sufficient, 10001 outOfRange. Share 10001 is outOfRange. `coverageInputMatches` and the input layer are distinct from the legacy `ValidationInput.nearTarget.coverageBp : Nat` encoding (missing is represented internally by zero only in its matching bridge).

The independent check also `#check`s `qualified_near_coverage_bounded` and `qualified_c6_lower` from `GlobalESGLean.Validation.BoundTheorems` (explicitly imported because `All` does not export that module); both remain available with their original pair-validation hypotheses and conclusions.


The only newly inspected theorem is `SBTiCoverageInput.missing_triggered_coverage_not_qualified`; `#print axioms` emitted `[propext]` (Lean core). Its explicit hypotheses are `share ≥ 4000` and `share ≤ 10000`; the conclusion is only that absent coverage evaluates to `missingCoverage` for the bounded triggered share. It does not prove a claim outside those bounds. P04 and P06 checks are executable `decide` assertions, not new theorems. No Mathlib was used; the implementation proof itself is by `simp`/`rfl` (Lean core), with no `omega` dependency used by this theorem.

## Unpassed IDs / follow-up

No standalone assertion failed; no code-review requirement ID is marked failed. The review remains partial in the important sense that source evidence, facility applicability, coverage inputs, completeness, narrative truth/sufficiency, and reporting boundaries require human review. These are recorded as limitations/follow-up, not proven code defects.

# Batch 02 A8 independent review — r4

Reviewer `A8-independent-r4`; reviewed 2026-12-21; Lean 4.19, no Mathlib; baseline/result/material commit `73ceb8904aed39e71304cbd6eb6cde75f1a1b362` (HEAD confirmed). Worktree was clean before edits. Material SHA-256 deliberately left blank pending A9 rule stabilization and calculation by A0.

## Reproduction / fixed failures

Executed in `/home/user/GlobalESGLean` with `PATH="$HOME/.elan/bin:$PATH"`:

| Command | Exit | Evidence |
|---|---:|---|
| `lake env lean GlobalESGLean/Business/Regression.lean` | 0 | Existing regression file compiles. |
| `lake env lean tools/reviews/A8Check.lean` | 0 | Prior independent checks compile. |
| `lake env lean tools/reviews/Batch02Check.lean` | 0 | Existing checks plus this pass's SBTi cross product and independent energy boundary assertions compile. |

The assignment refers to 14 prior missed cases and Appendix C, but neither the handbook/Appendix C fixture list nor the 14 case identifiers are present in this checkout. Therefore no claim is made that those specific defects were reproduced; the directly available sample commands above all pass. The first expanded Batch02Check attempt failed (exit 1): four expected cases for share 3999 + exception unknown + numeric coverage were incorrectly expected below/sufficient; actual behavior is applicabilityPending. Corrected expectation table, rerun exit 0. This is a test-author expectation correction, not an implementation failure.

## A6-3 PAT cross product

Public functions reviewed: `facilityFinding`, `targetFinding`, `remedyApplicability`, `remedyFinding`. The file now has independent `decide` assertions for each facility × target pair (12) plus remedy boundary cases inherited and retained from previous examples. Distinguishers: `.no/.achieved` and `.no/.notAchieved` → conflict, versus `.no/.unanswered` → followUpNotApplicable; `.yes/.notAchieved` → reported versus `.yes/.unanswered` → unresolved; `.unknown/.notAchieved` → reported target but remedy remains unresolved. Remedy `.described`/`.explicitlyNone`/`.blank` distinguish reported/notReported/unresolved when applicable. **Caveat:** handbook §6 A6-3 expected table was unavailable, so I could not substantiate the required 36 independent three-dimensional expected cells. The current tests do not claim all 36 PAT combinations were individually asserted. This remains a follow-up rather than a silent pass.

## SBTi C6 and energy

`evaluateC6` cross product appended: share {3999,4000} × exception {false,true,unknown} × coverage {missing,0,6699,6700,10000,10001}; all 36 expected outcomes independently encoded and compiled. 10001 returns outOfRange before applicability; below 4000 + exception false is notApplicable; below 4000 + exception unknown is applicabilityPending (even with an in-range number); boundary 4000 uses coverage; 6699/6700 distinguish threshold. `qualified_near_coverage_bounded` and `qualified_c6_lower` remain `#check`ed; output confirms upper bound 10000 and lower bound 6700 under their stated pair-qualified hypotheses. The requested separate runtime replays of `qualified_near_coverage_bounded` and `qualified_c6_lower` are theorem signatures, not evaluations; they compiled through the standalone check.

Energy independent tests: missing component, mixed units incomparable, explicit zero accepted, fixed-slot missing component count, empty component list `.notDisclosed`, one-unit additive mismatch, zero denominator intensity. Public `EnergyDisclosure.evaluatePreviousYear` exists and maps the previous-year value through `evaluate`; this pass did not construct a fixture asserting a failing previous-year field and year label because the API returns only `Option (Check × Check × Check)` and has no year label. Hence requested prior-year pinpoint behavior remains unverified. No claim that an unselected disclosure is a violation: empty parts with provided total → `.notDisclosed`.

## ID-level review and regression controls

`code.csv` records the requested IDs P06-PAT-001/002/003, P02-C6-001/002/003, and P04-ENERGY-001..006 as reviewer A8-independent-r4, with both commit fields at baseline HEAD. Source review remains pending where source applicability/evidence cannot be established from code. Material hashes are blank pending A9/A0.

T05 control requests (irrelevant-file-only change stays passing; actual dependency change fails) were not executed: this checkout supplies no T05 procedure/fixture and no §6 handout. No synthetic result is represented as a genuine T05 control. Validation command exit 0 above is the sole observed pass. Unpassed items: 14-case Appendix C reproduction, complete PAT 36-cell table assertion, year-labelled prior-year error, and T05 pair. No module source or tool was modified; only review files were changed.

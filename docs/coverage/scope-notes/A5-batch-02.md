# A5 / batch-02 upgrade scope — round 5

## C6 source resolution

Checked SBTi Corporate Net-Zero Standard v1.1 (2023), printed/PDF p.50. C4 is under §7.4.1.3 and supplies the applicability trigger: Scope 3 share >=40% of total Scope 1+2+3, or fossil-fuel sale/distribution requiring targets irrespective of share. C6 is under §7.4.1.4 (Emissions coverage), and requires near-term reduction and/or supplier/customer engagement targets collectively covering at least 67% of total reported and excluded Scope 3 emissions, considering each category's minimum boundary. R2 says optional emissions outside the minimum boundary cannot count toward C6. Thus 4000 bp itself triggers C6 even when fossilFuelSales is unknown; 6700 bp is the coverage pass threshold. Keep C4 and C6 locators distinct in citations, while a combined test may cite both. No new interpretation was needed.

## Corrected C6 expectation matrix

Numeric share/coverage range validation [0,10000] occurs first; an out-of-range numeric value is `outOfRange` even if applicability is pending.

| Share bp | Exception | Coverage bp | Expected |
|---:|---|---:|---|
| 4000 | unknown | 0 | belowThreshold |
| 4000 | unknown | 6699 | belowThreshold |
| 4000 | unknown | 6700 | sufficient |
| 4000 | unknown | 10000 | sufficient |
| 4000 | unknown | missing | missingCoverage |
| 4000 | unknown | 10001 | outOfRange |
| 3999 | unknown | legal numeric (0/6699/6700/10000) | applicabilityPending |
| 3999 | unknown | missing | applicabilityPending |
| 3999 | unknown | 10001 | outOfRange |
| 3999 | false | legal or missing | notApplicable |
| 3999 | true | 0/6699 | belowThreshold |
| 3999 | true | 6700/10000 | sufficient |
| 3999 | true | missing | missingCoverage |

## Old row to stable case ID crosswalk

CSV line numbers below refer to the pre-edit file (header is line 1). No scenario was removed or deduplicated; each existing scenario receives its own case ID.

- 2–21: retain each scenario stem and append `-r<old-line-number>`, except line 18 → `P04-ENERGY-006-yes-with-agency`, line 19 → `P04-ENERGY-006-yes-no-agency`. Input/expected remain; line 19 is explicitly a Yes-without-agency case.
- 22–56 and 64: `P02-C6-003-s<share>-<exception>-c<coverage>`, substituting the exact input tuple values; e.g. old line 40 → `P02-C6-003-s4000-false-c0`; old line 52 → `P02-C6-003-s4000-unknown-c0`; old line 64 → `P02-C6-003-s3999-false-cmissing`. Expected states are corrected per matrix above.
- 57–62: preserve scenario name as case stem and append `-assert-001`, `-assert-002`, or `-assert-003` according to assertion target. Row 57 → unknown facility `...-assert-001`; 58/59 → no-facility `...-assert-001`; 60 → yes facility, unanswered target `...-assert-002`; 61 → yes facility, unmet target/remedy `...-assert-003`; 62 → yes facility, achieved target `...-assert-002`. Remediation is not applicable when target achieved. These rows intentionally retain distinct source linkage to SEBI-BRSR Principle 6 EI2 p.22.

## A7/A6/A8 handoff: expanded scope and independent expected outcomes

- **A7 (source/evidence coverage):** check clause locator and source fidelity; C4 trigger is §7.4.1.3, C6 coverage is §7.4.1.4; R2 affects qualifying coverage only. Validate minimum-boundary category eligibility, reported+excluded denominator, target mode, fossil-fuel activity evidence, and evidence provenance as human-review blockers.
- **A6 (implementation):** independently test numeric bounds first; share 4000 triggers C6; share 3999 plus exception false is N/A; share 3999 plus exception unknown is pending; share 3999 plus exception true is applicable. Coverage below 6700 fails, >=6700 passes, missing applicable coverage is missingCoverage. Out-of-range (including 10001) wins over pending.
- **A8 (independent validation):** reproduce the matrix above without relying on current implementation output; specifically check the four 4000/unknown cases 0, 6699, 6700, 10000, plus missing and 10001, and 3999/unknown legal/missing/out-of-range. Check every case ID unique and 8 CSV columns retained.
- P04: independently assert energy disclosure completeness, per-FY A+B+C / D+E+F identity and compatible units, and conditional agency requirement only when answer is Yes.
- P06: split facility applicability (001), target outcome/answer-state (002), and unmet-target remedy (003) into separate assertions; no facility vs unknown and unanswered vs not achieved remain distinct.

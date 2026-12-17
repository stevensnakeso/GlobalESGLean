# A0 baseline (Round: 资料补全与 Lean 规则转换)

- Baseline commit: `ff3767fa61124b97783984365d4f3c8bb6ddca9d` (main)
- Dispatch generation: `git show ff3767f:official_sources/*.csv` via the README §3 script.
- Group counts: A1 = 17 (priority_batch=1 link-only), A2 = 19 (priority_tier=1 history),
  A3 = 8 (2 download-failed + 6 not-found); 44 unique version keys total;
  main ledger 721 records (98 downloaded / 572 link-only / 43 history / 6 not-found / 2 failed).
- Dispatch CSVs: `docs/coverage/dispatch/A1.csv`, `A2.csv`, `A3.csv` (temporary working material).
- Pilots: P01–P03 SBTi v1.1 (2023); P04 SEBI BRSR 2021 format; P05 PCAF Global Standard 2022.
- Shared requirement ID: P01-R2-001 (R2); P02/P03 reference it.

## A0 decisions (recorded 2026-12-17)
1. P02-C6-002: `Target.coverageBp` is `Nat` and cannot express "not provided". Recorded as a
   limitation with a failing sample (pairInputAtCoverages 4000 0 9000 → C6 fail); the
   missing/provided input-layer distinction is a future design item and is NOT claimed covered.
2. P05-SOV-003: the verifiedDenominator evidence/date/source contract is an INTERNAL control
   (kind=derived), not a PCAF source requirement; valuation-alignment/proxy strategy stays
   flagged for human review.

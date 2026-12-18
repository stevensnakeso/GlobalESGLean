# A0 acceptance record (Round: 资料补全与 Lean 规则转换)

## Work-package completion
| Package | Result | Notes |
|---|---|---|
| A1 official links | 17/17 concluded | verified 1, partial 7, blocked 9; all with blocker/next_action |
| A2 history versions | 19/19 concluded | all partial (ledger evidence insufficient); 4 candidate relations, none confirmed |
| A3 anomalous sources | 8/8 concluded | verified 1 (UK outcome), partial 4, blocked 3; CSV rebuilt by A0 after agent column issue |
| A4 inventory | 5 tables consistent | 721 keys / 84 artifacts / 95 modules / 248 M49 codes; links.csv 721 rows |
| A5 provisions | 5/5 pilots | 18 requirement IDs + shared P01-R2-001; scope notes for all pilots |
| A7 text review | 18/18 pass | after A0 decisions on P02-C6-002 and P05-SOV-003 |
| A6 implementation | 8 implemented / 7 partial / 4 none (19 unique IDs) | bindings P01–P05.csv; no new tests (existing regressions reused) |
| A8 code review | 18 pass records (round 1); round 2 re-review in progress for P04 renumbered IDs | no items bounced back to A6; axioms limited to propext/Quot.sound |
| A9 coverage tooling | delivered | check/test/generate_coverage.py; 8 failure samples rejected (+1 normal baseline); generator stable; report regenerated identically twice |

## A0 sync checks
- [x] qualified_near_coverage_bounded restored to the audit manifest (id sbti-near-coverage-bounded);
      qualified_c6_lower retained; audit count 19 (18 prior + sbti-near-coverage-bounded); check_axioms PASS.
- [x] test_online_check.py + test_coverage.py + check_coverage.py added to the offline CI job.
- [ ] Manual online-source-availability run: NOT EXECUTED yet (workflow_dispatch only);
      no run link recorded; it must not be counted as body-readable evidence.

## First-batch exit conditions (manual §7)
- 核查完成: 44/44 keys have evidence and classification (1 verified, 11 partial, 6 blocked + A2 all-partial nuance recorded in findings); blocked items have owners (next_action). NOT all 44 are "资料已补齐" — the two metrics remain distinct.
- 盘点完成: four inventories set-checked (721/84/95/248); 98↔67 relationship explained per path.
- 试点清点完成: 5 pilots with boundaries, locators and full requirement lists; A7 checked for omissions.
- 实现验收: implemented requirements have three-class tests where existing regressions cover them; partial/none listed per item. A6 added no new tests — A8 independently re-ran distinguishing cases.
- 工程验收: failure samples rejected; report regenerates identically; CI additions staged (remote run pending push).

## Statistics notes (2026-12-18)
- Download counts are split in the coverage report: 98 ledger `downloaded` rows vs 20
  history-incomplete rows that have local files; online-only bodies without local copies
  are listed separately and are NOT judged unreadable merely for a missing path.
- The PCAF official-key record and its candidate alias are counted separately: the official
  version key (PCAF-Global-Standard-2022 / 2022) is the ledger-matched record; the candidate
  alias is a screening placeholder, not a confirmed version relation.
- 19/19 dual-review means review records are complete; it does NOT mean 19 requirements are
  implemented. Full-repository regulation conversion rate remains unknown.

## Open items
- Review-freshness binding to reviewed content requires an explicit material
  revision/hash field in the review tables. Until then, pass records are anchored
  to source commit ff3767f (business code) and material-version checks are
  pending; the checker deliberately omits a git-diff freshness test that would
  otherwise produce 38 false positives against the pre-material commits.
- A2: 19 records need original-text/replacement-announcement evidence before status upgrades.
- A3: blocked items (MAS maintenance, EUR-Lex bot-block, identity mismatches) need manual retrieval.
- Manual online job: run once and record link/report/exception list.
- Provision coverage per document remains "未知" until full-text clause inventories are completed.

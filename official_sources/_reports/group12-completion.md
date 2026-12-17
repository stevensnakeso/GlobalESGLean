# Group 12 completion and evidence tally

Date: 2026-12-17 (Asia/Shanghai). No commit was made.

## Completed registration actions

- Retry scope: JP-MOE-GF/2020 successfully retrieved from the official endpoint; verified 7,860,066 bytes, PDF 1.6, 92 pages, page-one title and substantive opening body; SHA-256 `ffc26767c3e086218c3cd5a68c0f826b04090ce17feaaeb7c471600e97996603`. Local file `official_sources/asia-pacific/JP/JP-MOE-GF_2020.pdf`; digest registered in `hashes.csv`, `SHA256SUMS.txt`; matching version row marked downloaded. MAS `SG-MAS-SGX` and `SG-MAS-SD` retries produced maintenance HTML rather than normative text; evidence and recheck conditions are in `download-failures-review.md` and `review-status.md`.
- History: `history-record-checks.csv` has 43/43 rows, one per history-incomplete record, with related family/same-ID ledger rows, interval and supersession findings, and tiered next action. Tiers 1/2/3: 19/13/11. Exactly two IDs (EU-ESRS-2023, UK-FCA-SDR) have another same-ID version row; 41 currently lack a second same-ID row. Since effective/repeal dates are not established for the seed histories, the register explicitly does not assert legal gaps/overlaps/supersession without evidence; those items remain pending source/chronology research.
- Link-only: `link-only-register.csv` contains all 572/572 `official-live-link-only` rows. Batch counts 1/2/3: 17/223/332. Each row has a triage registration timestamp (`2026-12-17T12:10:53+08:00`), a separate blank source-verification timestamp, `change_status=not_checked`, a scope note, priority, and a retain-link-only decision pending exact-source and license verification. Timestamp records registration, not an unperformed endpoint check; no false claim of unchanged content is made.
- Per-file review: `review-status.md` now has six inspected-source entries: four PDFs requiring further review, two MAS maintenance-page blockages. OCR, page completeness, table layout, reuse license and alternate-acquisition states are explicit; uninspected sources remain unreviewed.

## Three-category tally (whole 721-row versions ledger)

These categories represent **complete source-quality review**, not merely existing ledger status:

| Category | Count | Definition / evidence |
|---|---:|---|
| Completed | 0 | No record has all applicable content, completeness, OCR/page, table, maintenance-shell, redistribution-license and alternative-acquisition review dimensions closed. JP-MOE-GF and ESRS PDFs have targeted title/text/structure checks, but remain review-required. |
| Pending review | 713 | 98 downloaded + 572 official-live-link-only + 43 history-not-complete. The 43 and 572 received row-level triage/register entries; substantive historical chronology or live-source checking remains open. |
| Blocked | 8 | 2 download-failed (both Singapore MAS URLs returned HTTP 200 maintenance pages, not source text) + 6 not-found investigations. The six findings and reopen conditions are documented individually in `not-found-review.md`. |

The six-entry itemized `review-status.md` slice has its own disjoint counts: completed 0, review-required 4, blocked 2. The rest of the ledger is not misrepresented as inspected. The register tasks are complete as registrations; full legal/source research remains pending.

## Validation evidence

- `python3 tools/check_ledger.py` — PASS: columns, statuses, dates, keys and present-file hashes validated.
- `python3 tools/verify_hash_prefixes.py` — PASS: 54 Lean SHA-256 references uniquely resolve; 89 full digest entries verified against local files.
- `python3 tools/test_source_validation.py` — PASS: negative fixtures reject a wrong downloaded path, empty downloaded path, full-digest/file mismatch, empty hash-sidecar path, and ambiguous Lean digest prefix.
- CI offline-source-validation job invokes `check_ledger.py`, `verify_hash_prefixes.py`, and `test_source_validation.py`.
- No Lean build was run for this register-focused follow-up.

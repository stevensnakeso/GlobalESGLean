

## Retry outcome (2026-12-17)

| Record | Retry evidence | Result / status | Recheck condition |
|---|---|---|---|
| `JP-MOE-GF` / Green Bond and Sustainability-Linked Loan Guidelines 2020 | Official endpoint `https://www.env.go.jp/content/000042340.pdf` returned HTTP 200; `curl -L` retrieved exactly 7,860,066 bytes. `pdfinfo`: PDF 1.6, 92 pages, unencrypted, A4. `pdftotext` page 1 title: “Green Bond Guidelines / Green Loan and / Sustainability Linked Loan Guidelines / 2020”; page 2 includes substantive foreword and 2020 context. Full SHA-256 `ffc26767c3e086218c3cd5a68c0f826b04090ce17feaaeb7c471600e97996603`. | Successfully downloaded and verified; ledger now `downloaded`, local path `official_sources/asia-pacific/JP/JP-MOE-GF_2020.pdf`; digest added to both `hashes.csv` and `SHA256SUMS.txt`. The previously truncated Wayback file remains audit evidence and was not used. | Recheck if official endpoint changes/redirects or future content comparison identifies a revised 2020 edition; the PDF is validated for title, substantive opening pages, structural completeness and 92-page count. |
| `SG-MAS-SGX` / seed edition | Repeat `curl -L` captured 853,815 bytes; HTML `<title>Maintenance</title>`, body contains “maintenance”; `web_fetch` also returned HTTP 200 with “Maintenance”. | Blocked: HTTP 200 is a maintenance response, not a source document. Do not promote/archive this response as normative text; retain `download-failed` and existing evidence. | Identify the exact operative MAS/SGX instrument and edition; retry its specific official URL when available and validate title/body/structure. |
| `SG-MAS-SD` / 2024-current | Repeat `curl -L` captured 853,816 bytes; HTML `<title>Maintenance</title>`, body contains “maintenance”; `web_fetch` also returned HTTP 200 with “Maintenance”. | Blocked: no substantive sustainability-reporting rule text retrieved. Retain `download-failed` and existing evidence. | Identify exact operative MAS instrument/version (and historical editions); retry the exact official instrument URL when service/source is available. |

The failed MAS captures remain unfit as source evidence; a successful status code alone does not constitute successful retrieval.


## Offline validation implementation (Group 12 follow-up)

`tools/check_ledger.py` now rejects a `downloaded` version with an empty `local_file` or a path that does not resolve to a regular file. `tools/verify_hash_prefixes.py` now validates every hashes.csv full digest against the referenced local file, rejects blank/missing/escaping paths, then checks each Lean SHA-256 prefix resolves to exactly one full digest. `.github/workflows/ci.yml` offline-source-validation job calls both checks and `tools/test_source_validation.py`.

The negative-fixture test passed locally: it constructed temporary records with a downloaded path mismatch, an empty downloaded path, a mismatched full digest, an empty hash-sidecar path, and two full digests sharing a Lean prefix; all were rejected. The test prints `PASS: failure fixtures rejected path/digest mismatch, ambiguous digest prefix, and empty paths`.

**Current validation caveat:** the full ledger and digest check was not clean at last run because `versions.csv`/its existing SHA256SUMS row was being edited concurrently and that whole-file checksum became stale. Synchronize/regenerate the versions.csv checksum after concurrent ledger edits settle, then rerun both offline checks. Lean build was not run as part of this source-register task.

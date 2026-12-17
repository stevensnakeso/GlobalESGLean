# Official ESG Sources and Version Archive

This is a **versioned, best-effort archive of the documents currently indexed in this repository**, not an exhaustive archive of every ESG law or every historical edition worldwide. For each captured edition, retain the official source URL, local path where retrieval succeeded, and checksum. Live regulator/standard-setter sources remain authoritative. The per-edition ledger is [`versions.csv`](versions.csv).

## Archive contents

- `versions.csv` — current source edition ledger; `local_file` paths are relative to the repository root.
- `JURISDICTION_SCOPE_M49.csv` — UN Statistics Division M49 country-or-area baseline (248 entries); `review_status=pending` until a regional collection pass records the jurisdiction-specific ESG instrument(s) or a sourced no-independent-framework conclusion.
- `SHA256SUMS.txt` — checksums grouped as source artifacts followed by index/ledger files (`README.md`, `registry.csv`, `versions.csv`); regenerate the index group last after edits.
- Inventory boundary: checksum entries enumerate captured files explicitly; top-level underscore directories are auxiliary/audit material, not automatically source documents. `europe/_m49/m49.html` is auxiliary geographic reference material and is intentionally outside the normative-source checksum inventory; raw file totals must not be interpreted as regulation counts.
- `COVERAGE_AUDIT_2026-12-15.md` — jurisdiction coverage crosswalk against the IFRS Foundation 2026 progress list, with missing-jurisdiction backlog and scope limitations.
- `MANUAL_COLLECTION_CHECKLIST.md` — consolidated manual-retrieval checklist generated from `versions.csv`: documents that failed automated mirroring (A), documents not found and needing investigation (B), live-link-only references (C), and seed entries with incomplete history coverage (D).
- `_fragments/` — per-region collection outputs (CSV ledgers) kept for provenance of how the master ledger was assembled.
- `_reports/` — per-region collection reports: frameworks found per jurisdiction, downloaded files with SHA256, and per-jurisdiction manual-collection notes.
- `_certs/` — CA bundles assembled to repair incomplete server certificate chains (e.g. `ca-bundle-hkex-r36.crt` adds the Sectigo OV R36 intermediate required by `*.hkex.com.hk` rulebook hosts).
- Geography folders use **ISO 3166-1 alpha-2 jurisdiction codes** after the region, e.g. `africa/ZA/`, `asia-pacific/HK/`, `latin-america/BR/`, and `middle-east/AE/`. US/Canada federal documents are nested as `north-america/US/Federal/` and `north-america/CA/Federal/`.
- `europe/EU/` contains EU-wide supranational instruments; `europe/RU/` contains Russian Federation sources (UN M49 Eastern Europe classification).
- `global/<Organization>/` contains international standards bodies. Canonical slugs include `GRI`, `GHG_Protocol`, `TCFD`, `TNFD`, `IFRS`, `SBTi`, `PCAF`, `ICMA`, `CDSB`, `SASB`, and `NGFS`.
- `asia-pacific/HK/history/` and `asia-pacific/IN/history/` hold historic local editions.
- `africa/`, `asia-pacific/`, `europe/`, `latin-america/`, `middle-east/`, and `north-america/` contain the geographic jurisdiction materials; `global/` is reserved for international standards bodies.
- `_fragments/` are immutable collection-time snapshots; if their file paths differ from today’s layout, use `versions.csv` (canonical) for the current path.

## Version coverage captured in this pass

- **Hong Kong:** HKEX 2015 and 2019 ESG consultation/conclusion materials; archived Appendix C2 in Traditional Chinese for the period 2023-12-31 to 2024-12-31; HKEX 2024 climate consultation conclusions and implementation guidance; HKFRS/ISSB materials; policy roadmap; local building GHG guide. The `en-rules.hkex.com.hk` rulebook host serves an incomplete TLS chain (missing the Sectigo OV R36 intermediate); retrieval was repaired on 2026-12-15 by appending that intermediate (AIA: `http://crt.sectigo.com/SectigoPublicServerAuthenticationCAOVR36.crt`) to a local CA bundle kept at `_certs/ca-bundle-hkex-r36.crt`, which unlocked the Appendix C2 English snapshot and current rulebook text (both now mirrored).
- **India:** 2021 BRSR format, 2023 BRSR Core circular and FAQ, 2024 expert recommendations, and the 2024 Industry Standards on Reporting of BRSR Core.
- **EU:** original ESRS delegated regulation and later 2025/1416 amendment are recorded; EUR-Lex returned HTTP 202 / zero-byte responses to automated requests in this environment. Use its official live/consolidated pages and the status notes in `versions.csv`.
- **GRI:** downloaded GRI 305: Emissions 2016 English and Chinese versions plus the GSSB-approved GRI 102: Climate Change 2025 text and an earlier approval-stage draft. GRI 102 takes effect on 2027-01-01; GRI 305 disclosures 305-1 through 305-5 are superseded then.
- **GHG Protocol:** Corporate Standard, Scope 3 Standard, Scope 2 Guidance and the 2024 Scope 2 revision framework are included. The revision framework is not itself a new standard.
- **Other jurisdictions:** the seed registry has official links for US/California, UK, Australia, Canada, China, Japan, Singapore, Brazil and South Africa. Historical-version completeness is not established for those sources; see their rows in `versions.csv`.

## Global expansion pass (2026-12-15)

A parallel collection pass extended the ledger from 66 to 220 rows covering ~40 jurisdictions plus the major global standards bodies, and added 11 newly mirrored documents (plus refreshed ledger/metadata checksums):

- **Mirrored (new):** South Africa Green Finance Taxonomy train-the-trainer (2022), Kenya NSE ESG Disclosures Guidance (2021), Mauritius corporate & green bonds guideline (2021), DFM ESG reporting guide (2025), ADX ESG disclosure guidance (2025), TCFD final recommendations (2017) and status reports (2021/2022/2023), TNFD Recommendations v1 (2023) and LEAP guidance v2.
- **Ledger-only:** ~110 live-link references and ~38 documented retrieval failures (EUR-Lex HTTP 202, SEC anti-bot, HKEX TLS chain, JP-MOE 403, etc.), each with the official URL and the reason. See [`MANUAL_COLLECTION_CHECKLIST.md`](MANUAL_COLLECTION_CHECKLIST.md).
- Per-region working papers are preserved under `_reports/` and `_fragments/`.

## Browser-assisted retrieval round (2026-12-15, round 2)

Four parallel sub-agent passes attacked the blocked/not-found groups using a headless-browser toolkit (remote Firefox + geckodriver; sessions created with `-headless`, PDF retrieval via `pdfjs.disabled` preference). Result: 14 new mirrored documents, mandatory-collection list cut from 37 to 20:

- **EUR-Lex (8):** NFRD 2014/95, CSRD 2022/2464, ESRS 2023/2772, EU Taxonomy 2020/852, Climate DA 2021/2139, Complementary DA 2023/2485, Disclosure DA 2021/2178, SFDR 2019/2088 — captured as EUR-Lex HTML pages, breaking the HTTP-202 zero-byte block that defeated plain curl. Still blocked: consolidated ESRS 2025-01-01 text and the 2025/1416 amendment (browser session timeouts).
- **India SEBI (1):** BRSR Circular 562 (2021-05-10) located via the circulars index; verified distinct from the existing Annexure I format mirror.
- **Global standards (4):** PCAF Global GHG Accounting & Reporting Standard Part A 2nd edition (2022); SBTi Corporate Net-Zero Standard — note the mutable URL now serves v1.3.2 (Nov 2026), mirrored as such, plus the archived legacy v1.1 (2023); Bank of Russia sustainability XBRL taxonomy v7.5.1.0 (HTML); CVM Resolution 244/2026 official announcement (HTML; resolution PDF still behind a 403 challenge).
- **Investigated not-found conclusions:** UK green taxonomy formally abandoned (gov.uk consultation outcome, 2025-07-15); Netherlands/Sweden/Ukraine/Oregon/New Jersey have no standalone national ESG disclosure framework (CSRD/ESRS or sectoral rules apply); Finland routed to Finlex/CSRD implementation.
- **Still manual:** JP-MOE green bond guidelines (403 on all paths, likely geo/bot restriction), OJK POJK 51/2017 (Request Rejected), JSE sustainability guidance (anti-bot challenge), Nigerian NSE legacy domain (redirects to unrelated site), SEC final-rule PDFs (rate-threshold 403), OSFI B-15 PDF (404). See checklist group A.
- Working papers: `_fragments/*-round2.csv` and `_reports/*-round2.md`.

## Alternative-methods round (2026-12-15, round 3)

Three parallel sub-agent passes (plus lead-fetched items) attacked the remaining blocked groups using methods other than browser automation — primarily **Wayback Machine snapshots**, official alternate endpoints, and legal-database mirrors. Result: 11 new validated mirrors (plus one truncated Japan 2020 PDF now marked failed); see current gaps in `MANUAL_COLLECTION_CHECKLIST.md`.

- **EUR-Lex (2):** consolidated ESRS text as of 2025-01-01 and the 2025/1416 stop-the-clock amendment — both retrieved as PDF via Wayback snapshots (the live PDF endpoint still returns HTTP 202 zero-byte). The original 2023/2772 PDF remains blocked; its HTML page is already mirrored.
- **Japan MOE (2 verified + 1 invalid):** Green Bond / Sustainability-Linked Bond Guidelines 2022 (Japanese) and 2024 editions were structurally valid PDFs. The 2020 Wayback object was exactly 5 MiB and is truncated (missing trailer/xref), now removed from the usable source directory and preserved under `_reports/invalid_downloads/`; it is marked `download-failed` pending a complete replacement.
- **US SEC (3):** climate rule (33-11275), human capital (33-10825), cybersecurity (33-11216) final-rule PDFs via Wayback snapshots, bypassing the anti-bot 403.
- **Canada OSFI (2):** Guideline B-15 climate risk management final (2023-03-31) in English and French, via the `print/pdf` endpoint that the document-library path 404s on.
- **Indonesia OJK (1):** POJK 51/2017 obtained via the national legal database mirror (peraturan.bpk.go.id); flagged for verification against the OJK original.
- **South Africa JSE (1):** 2022 sustainability disclosure guidance via an alternate official JSE path after the documented link 403'd.
- **SFDR survey:** no adopted amendment yet; the review proposal (COM/2025/841, aligning with the Omnibus simplification package) is recorded as a live-link ledger row.
- **Nigeria (manual retrieval):** NSE 2018 sustainability disclosure guidelines were manually retrieved by the user on 2026-12-15 and verified (SEC approval 2018-11-09); mirrored as `africa/NG/NG_NSE_Sustainability_Disclosure_Guidelines_2018_en.pdf`.
- Working papers: `_fragments/*-round3*`/`asia-alt3` CSVs and `_reports/*` equivalents.

## Jurisdiction coverage audit (2026-12-15)

The archive is **not a complete global country-by-country collection**. The crosswalk in [`COVERAGE_AUDIT_2026-12-15.md`](COVERAGE_AUDIT_2026-12-15.md) compares the ledger with a 45-jurisdiction ISSB progress reference set: 8 have at least one related local artifact (often partial), 19 have only links, and 18 have no corresponding country-specific ledger row. The report lists those 18 high-priority gaps and wider regional screening omissions. Missing rows are **not evidence that no local framework exists**; they are unassessed until checked against regulator/official-gazette sources.

The 2020 Japan MOE PDF has also been reclassified: the Wayback copy was truncated at 5 MiB and fails PDF trailer/xref validation. It is marked `download-failed` and preserved only as an invalid-download audit sample under `_reports/invalid_downloads/`.


## Retrieval limitations and integrity

A request for “all files and all versions” cannot be guaranteed from this seed corpus: some issuing bodies provide only a changing live rule page, some source editions are superseded without a public archive, and some file servers rejected automated requests. These cases are marked `official-live-link-only`, `download-failed`, or `blocked-http-202` rather than silently treated as complete. Do not bypass TLS validation or copy copyrighted standards that are not authorized for redistribution.

Checksums are generated for every captured source artifact. File names encode document/version where known. Original names and effective dates should be retained when adding further editions.

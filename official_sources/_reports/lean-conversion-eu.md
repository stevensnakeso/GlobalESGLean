# EU Lean conversion batch report

Generated from the assigned EU source set. Checksums are the first 12 hex characters from `official_sources/SHA256SUMS.txt`.

| source path | sha256 (short) | module path | what was formalized | notes/skips |
|---|---|---|---|---|
| official_sources/europe/EU/CSRD-2022-2464.html | f5c60b39543a | GlobalESGLean/Sources/EU/CSRD.lean | CELEX/path/checksum metadata and explicit deferred-conversion marker | Mirrored EUR-Lex file is head-only (no Articles/Annexes); live CELEX TXT returned HTTP 202 with empty body and PDF fallback was unavailable; no normative claims |
| official_sources/europe/EU/ESRS-2023-2772.html | af5f58ef64de | GlobalESGLean/Sources/EU/ESRSHTML.lean; substantive selected rules in ESRS.lean | Metadata-only mirror plus ESRS 1 double materiality, ESRS 2 general gate, E1-6 GHG totals/intensity | HTML capture head-only; selected B-marked provisions derived from consolidated PDF |
| official_sources/europe/EU/EU-Taxonomy-2020-852.html | 58f420ad7191 | GlobalESGLean/Sources/EU/TaxonomyHTML.lean | CELEX/path/checksum metadata | Head-only mirror; live TXT HTTP 202 empty/PDF unavailable; normative taxonomy objectives/DNSH skipped honestly |
| official_sources/europe/EU/Climate-Delegated-2021-2139.html | 9cccf6962d | GlobalESGLean/Sources/EU/ClimateDelegatedHTML.lean | Metadata only | Head-only mirror; live retrieval unavailable; climate technical-screening criteria skipped |
| official_sources/europe/EU/Taxonomy-Disclosure-2021-2178.html | 15d2c424001d | GlobalESGLean/Sources/EU/TaxonomyDisclosureHTML.lean | Metadata only | Head-only mirror; live retrieval unavailable; DNSH/PAS disclosures skipped |
| official_sources/europe/EU/Complementary-Delegated-2023-2485.html | c774ee465364 | GlobalESGLean/Sources/EU/ComplementaryDelegatedHTML.lean | Metadata only | Head-only mirror; live retrieval unavailable; amendments skipped |
| official_sources/europe/EU/NFRD-2014-95-EU.html | a362b3849e6d | GlobalESGLean/Sources/EU/NFRDHTML.lean | Metadata only | Head-only mirror; live retrieval unavailable; non-financial statement obligations skipped |
| official_sources/europe/EU/SFDR-2019-2088.html | 04828cdf4984 | GlobalESGLean/Sources/EU/SFDRHTML.lean | Metadata only | Head-only mirror; live retrieval unavailable; SFDR/PAI rules skipped |
| official_sources/europe/EU/history/ESRS-amendment_2025-1416_en.pdf | d5a72faf2fb1 | GlobalESGLean/Sources/EU/ESRSAmendment2025.lean | Article 2 date, Appendix C phase-ins (750 threshold, 1/2/3-year durations), ESRS 2 paragraph 17 summary evidence | Versioned separately from base ESRS; selected rows only, not every Appendix C row |
| official_sources/europe/EU/history/ESRS_consolidated_2025-01-01_en.pdf | a98a3351d1ba | GlobalESGLean/Sources/EU/ESRSConsolidated2025.lean (and ESRS.lean) | Consolidation metadata; preparation/value-chain transitions; Scope 3 refresh; E3-4 water metrics/intensity | Documentation tool disclaimer preserved; includes M1 despite printed 01.01.2025 header; selected provisions only |
| official_sources/europe/_m49/m49.html | (not in SHA256SUMS) | GlobalESGLean/Sources/UN/M49.lean | Non-normative `AreaCode` record, 3-digit validation and illustrative Afghanistan row | Statistical inventory, not ESG law; full 249-row table not reproduced |

## Verification

`lake --version` with `$HOME/.elan/bin` on PATH reported Lake 5.0.0-6caaee8 (Lean 4.19.0). The final project build is run by the lead agent after sibling modules settle; these modules avoid edits to existing files and lakefile.

## EUR-Lex full-text retrieval attempts (2026-12-16)

A dedicated retrieval pass over all eight instruments (CSRD, ESRS, Taxonomy,
Climate-Delegated, Taxonomy-Disclosure, Complementary-Delegated, NFRD, SFDR)
obtained **no authentic body text**: remote `curl` with browser User-Agent and
Accept headers, `format=HTML` variants, ELI URLs and the OJ-PDF endpoint all
returned HTTP 202 with empty or ~2 KB bodies; local `web_fetch` on the canonical
CSRD and ESRS URLs likewise returned HTTP 202 empty; the Wayback Machine
returned HTTP 429 (bot-traffic block, code N15). The metadata-only stubs
therefore remain unchanged. Retry once EUR-Lex bot protection loosens, or
supply the texts manually (they are paywalled-free public documents).

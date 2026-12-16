# EU Lean conversion batch report

Generated from the assigned EU source set. Checksums are the first 12 hex characters from `official_sources/SHA256SUMS.txt`.

| source path | sha256 (short) | module path | what was formalized | notes/skips |
|---|---|---|---|---|
| official_sources/europe/EU/CSRD-2022-2464.html | f5c60b39543a | GlobalESGLean/Sources/EU/CSRD.lean | Selected Article 19a/29a undertaking scope, five report areas, value-chain reach, ESRS basis and Article 34 assurance-provider/opinion model | Authentic OJ PDF `CELEX%3A32022L2464%3AEN%3ATXT.pdf` (75e720eb787d) manually retrieved 2026-12-16; enacted, not consolidated; HTML mirror remains head-only; simplified scope/assurance and no exhaustive ESRS or phase-in model |
| official_sources/europe/EU/ESRS-2023-2772.html; enacted PDF `OJ%3AL_202302772%3AEN%3ATXT.pdf` | HTML af5f58ef64de; OJ PDF 6ec2d176f65d | GlobalESGLean/Sources/EU/ESRSHTML.lean; selected related rules in ESRS.lean / ESRSConsolidated2025.lean | Enacted-text architecture: cross-cutting ESRS 1/2, ten topical standards, E1-1..E1-9 with exact titles and selective requirement/paragraph/datapoint-content map; E1-6 gross scopes, both Scope 2 bases, significant Scope 3 categories, totals and selected reporting evidence | Authentic OJ enacted 2023 text manually retrieved 2026-12-16; mirrored HTML remains head-only. Selective model only; not a complete datapoint catalogue, nor exhaustive compliance coverage; archived consolidated PDF modules remain distinct |
| official_sources/europe/EU/EU-Taxonomy-2020-852.html | 58f420ad7191 | GlobalESGLean/Sources/EU/TaxonomyHTML.lean | CELEX/path/checksum metadata | Head-only mirror; live TXT HTTP 202 empty/PDF unavailable; normative taxonomy objectives/DNSH skipped honestly |
| official_sources/europe/EU/Climate-Delegated-2021-2139.html; enacted PDF `CELEX%3A32021R2139%3AEN%3ATXT.pdf` | HTML 9cccf6962d; OJ PDF a87354152a71 | GlobalESGLean/Sources/EU/ClimateDelegatedHTML.lean | Annex I mitigation / Annex II adaptation; criterion-form taxonomy and bounded row structure retaining activity, substantial-contribution text, DNSH conditions, and source section; representative rows include solar PV, wind power, afforestation, and forest rehabilitation/restoration | Authentic enacted OJ text manually retrieved 2026-12-16; HTML remains head-only. Rows are representative paraphrases, not all activities or complete criteria; no exhaustive thresholds, evidence evaluation, or later consolidations modeled |
| official_sources/europe/EU/Taxonomy-Disclosure-2021-2178.html; enacted PDF `CELEX%3A32021R2178%3AEN%3ATXT.pdf` | HTML 15d2c424001d; OJ PDF 39b70a777522 | GlobalESGLean/Sources/EU/TaxonomyDisclosureHTML.lean | Article 2 undertaking disclosure scope; Annex I turnover/CapEx/OpEx KPI bounded model, methodology explanation and objective-level DNSH disclosure | Authentic OJ enacted text manually retrieved 2026-12-16; mirrored HTML remains head-only. Selective model; supplied assessments only, no screening thresholds. Principal-adverse-impact statements are SFDR disclosures, not modeled as requirements of this Regulation |
| official_sources/europe/EU/Complementary-Delegated-2023-2485.html; enacted PDF `OJ%3AL_202302485%3AEN%3ATXT.pdf` | HTML c774ee465364; OJ PDF 73edb17c2222 | GlobalESGLean/Sources/EU/ComplementaryDelegatedHTML.lean | Selected amendments to Annexes I/II of Delegated Regulation (EU) 2021/2139: manufacturing and transport criteria, adaptation services/nature-based solutions, DNSH criteria | Authentic OJ enacted text manually retrieved 2026-12-16; mirrored HTML remains head-only. Versioned amendment relationship explicit; headline areas only, no exhaustive thresholds or criteria evaluation |
| official_sources/europe/EU/NFRD-2014-95-EU.html | a362b3849e6d | GlobalESGLean/Sources/EU/NFRDHTML.lean | Article 19a/29a: public-interest/large/>500 employee scope, five non-financial statement areas, selected content gate and auditor presence check | Authentic OJ PDF `CELEX%3A32014L0095%3AEN%3ATXT.pdf` (b3e8e839bdd0) manually retrieved 2026-12-16; enacted, not consolidated; HTML mirror remains head-only; national options/exemptions simplified |
| official_sources/europe/EU/SFDR-2019-2088.html | 04828cdf4984 | GlobalESGLean/Sources/EU/SFDRHTML.lean | Metadata only | Head-only mirror; live retrieval unavailable; SFDR/PAI rules skipped |
| official_sources/europe/EU/history/ESRS-amendment_2025-1416_en.pdf | d5a72faf2fb1 | GlobalESGLean/Sources/EU/ESRSAmendment2025.lean | Article 2 date, Appendix C phase-ins (750 threshold, 1/2/3-year durations), ESRS 2 paragraph 17 summary evidence | Versioned separately from base ESRS; selected rows only, not every Appendix C row |
| official_sources/europe/EU/history/ESRS_consolidated_2025-01-01_en.pdf | a98a3351d1ba | GlobalESGLean/Sources/EU/ESRSConsolidated2025.lean (and ESRS.lean) | Consolidation metadata; preparation/value-chain transitions; Scope 3 refresh; E3-4 water metrics/intensity | Documentation tool disclaimer preserved; includes M1 despite printed 01.01.2025 header; selected provisions only |
| official_sources/europe/_m49/m49.html | (not in SHA256SUMS) | GlobalESGLean/Sources/UN/M49.lean | Non-normative `AreaCode` record, 3-digit validation and illustrative Afghanistan row | Statistical inventory, not ESG law; full 249-row table not reproduced |

## Verification

`lake --version` with `$HOME/.elan/bin` on PATH reported Lake 5.0.0-6caaee8 (Lean 4.19.0). After the current ESRS E1 and Climate-Delegated updates, `PATH="$HOME/.elan/bin:$PATH" lake build GlobalESGLean` completed successfully (exit 0).

## EUR-Lex full-text retrieval attempts (2026-12-16)

A dedicated retrieval pass over all eight instruments (CSRD, ESRS, Taxonomy,
Climate-Delegated, Taxonomy-Disclosure, Complementary-Delegated, NFRD, SFDR)
obtained no authentic body text at that time: EUR-Lex requests returned HTTP 202
with empty bodies and the Wayback Machine returned HTTP 429. Subsequently, the
authentic enacted OJ PDFs for ESRS, Climate-Delegated, CSRD and NFRD were manually placed
in the repository on 2026-12-16 and used for the two selective formalizations
above; their mirrored HTML files remain head-only. Other instruments remain
metadata-only pending authentic operative texts.

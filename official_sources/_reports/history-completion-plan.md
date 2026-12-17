# History completion plan (2026-12-17)

## Current ledger count and limits

The current `versions.csv` contains 43 `history-not-complete` rows (721 total). These rows explicitly say historical coverage is not established; date intervals are blank in most. Thus overlaps/gaps/supersession cannot be reliably resolved from the present rows alone. Search of Lean references shows at least active use of HKEX Appendix C2, HK climate guidance/FAQ, India BRSR family, GHG Protocol and GRI materials; searches for ID strings are not sufficient to prove non-use. The module-based shortlist below is a priority proxy, not a complete automated usage inventory.

## Fetch order

**Tier 1 — instruments represented in formalizations or high-stakes compliance logic:**
1. `EU-ESRS-2023`: retrieve prior/consolidated amendments and original/OJ lineage; record amendment effective dates and applicability, keep original instrument distinct from consolidated text.
2. `GLOBAL-GRI-305`, `GLOBAL-GRI-1`: fetch superseded editions/amendments with issue/effective dates; GRI 305 has local 2016 file; reconcile Chinese copy vs authoritative original before claiming full language coverage.
3. `GLOBAL-GHG-CORP`: retrieve previous Corporate Standard edition(s) and any formal amendments; distinguish draft/revision project from adopted text.
4. `HK-HKEX-ESG-CODE-C2`, `HK-HKEX-CLIMATE-IG-2024`, `HK-HKEX-CLIMATE-CONSULT-2024`, `HK-HKEX-GUIDANCE-ISSB-2024`, `HK-HKEX-FAQ-2026-EN` and `HK-HKICPA-HKFRS-S1S2`: correlate each existing current/historical snapshot with the rule-change dates; avoid treating consultation conclusions or FAQs as the rule itself. English/Chinese rows should link as translations, not separate legal lineage unless content differs.
5. `IN-SEBI-BRSR`, `IND-SEBI-BRSR-CIRC-2023`, `IND-SEBI-BRSR-FORMAT-2021`, `IND-SEBI-BRSR-MEMO-2021`, `IND-SEBI-BRSR-REC-2024`: retrieve circular supersessions/annexures and staged applicability dates; existing modules use the 2021 circular/format and 2023/2024 material.
6. `US-SEC-CLIMATE-2024`: preserve final rule, stay/litigation/rescission events as separate dated records; verify operative status instead of assuming supersession.
7. `CA-OSFI-B303`, `CA_OSFI_B15_history`: draft/consultation vs final 2025 guideline and effective-date transitions; represent draft and final separately.

**Tier 2 — active high regulatory relevance / major jurisdictions:**
`US-CAL-SB253` (statute and subsequent amendments/implementation), `UK-FCA-SDR` (policy statement and phased rules), `AU-ASIC-SR` (statutory reporting implementation and transition), `CN-MOF-BASIC` (trial basic standard, effective date and subsequent standards), `BR-CVM-193`, `BR-CVM-244` (adoption and amendments), `ZA-GFT` (taxonomy revisions), `HK-FSTB-ROADMAP-2024` (+ Chinese version), `HK-HKICPA-UPDATE-319`, `HK-EEB-EMSD-BLDG-GHG-2026`, `HK-HKICPA-GUIDANCE-PART1-2025`, `...PART2-2025`.

**Tier 3 — coverage portals / archive investigations:**
`CN-APAC-COVERAGE`, `HK-APAC-COVERAGE`, `JP-APAC-COVERAGE`, `IN-APAC-COVERAGE`, `ID-APAC-COVERAGE`, `SG-APAC-COVERAGE`, `CL_CMF_385_history`, `CO_SFC_Circular029`; determine whether these are actual instruments or discovery/coverage placeholders and replace broad periods with specific documents. Remaining `history-not-complete` rows (including `GLOBAL-IFRS-S1S2`, `UK-FCA-SDR`, `AU-ASIC-SR`) remain in the full inventory and should be worked by module use and regulatory effect.

The complete 43 IDs are: EU-ESRS-2023; GLOBAL-GRI-305; GLOBAL-IFRS-S1S2; US-SEC-CLIMATE-2024; US-CAL-SB253; UK-FCA-SDR; AU-ASIC-SR; CA-OSFI-B303; CN-MOF-BASIC; HKEX-ESG-ISSB; IN-SEBI-BRSR; BR-CVM-193; BR-CVM-244; ZA-GFT; IND-SEBI-BRSR-CIRC-2023; IND-SEBI-BRSR-FORMAT-2021; IND-SEBI-BRSR-MEMO-2021; IND-SEBI-BRSR-REC-2024; GLOBAL-GHG-CORP; GLOBAL-GRI-1; HK-HKEX-ESG-CODE-C2; HK-HKEX-CLIMATE-IG-2024; HK-HKEX-CLIMATE-IG-2024-ZH; HK-HKEX-CLIMATE-CONSULT-2024; HK-HKEX-GUIDANCE-ISSB-2024; HK-HKEX-FAQ-2026-EN; HK-HKEX-FAQ-2026-ZH; HK-FSTB-ROADMAP-2024; HK-FSTB-ROADMAP-2024-ZH; HK-HKICPA-HKFRS-S1S2; HK-HKICPA-UPDATE-319; HK-EEB-EMSD-BLDG-GHG-2026; HK-HKICPA-GUIDANCE-PART1-2025; HK-HKICPA-GUIDANCE-PART2-2025; CN-APAC-COVERAGE; HK-APAC-COVERAGE; JP-APAC-COVERAGE; IN-APAC-COVERAGE; ID-APAC-COVERAGE; SG-APAC-COVERAGE; CL_CMF_385_history; CO_SFC_Circular029; CA_OSFI_B15_history.

## Proposed per-version ledger completion

For every retrieved edition create a separate row (do not overwrite a previous edition): stable instrument `document_id`, explicit `version_or_period`, `valid_or_effective_from`, `valid_or_effective_to` (blank only for currently open interval), exact issuer/URL, local path, status `downloaded`, and notes with publication date, effective date, source edition, SHA-256 reference, and a `supersedes`/`superseded_by` relation. Record separate dated events for amendments, stays, consultations and translations. Before changing interval ends, validate the legal instrument's effective and repeal dates; don't infer them from publication date. Check chronology for interval gaps/overlaps and flag genuine concurrent editions (e.g., language/jurisdiction variants) rather than silently resolving them.

## Human review needed

Confirm what “actual usage” means (formalized rules only, or Lean imports/comments/provenance); determine the authoritative legal interval when instruments have delayed/staged applicability; decide whether parallel official-language records should be separate rows or linked translation variants. This plan does not assert any exact gap/overlap without full historical source verification.


## Group 12 row-level ledger check (2026-12-17)

Added `official_sources/_reports/history-record-checks.csv` (43 rows; Tier 1: 19, Tier 2: 13, Tier 3: 11). Each seed entry records same-document versions already present, any related companion family (translations/guidance/consultations remain distinct), whether an interval pair exists, and an action to verify official predecessor/successor editions and effective/repeal dates. This is a ledger-relationship audit, not a legal interval certification: empty or open intervals and missing predecessor editions are recorded as unresolved; no unverified gap, overlap, or supersession edge has been invented. In particular, the two UK-FCA-SDR entries show one dated 2023 policy statement but no validated end date or full chronology; EU-ESRS entries include the seed, enacted OJ, consolidated 2025, and 2025 stop-the-clock event, which are not treated as equivalent instruments or assumed supersession.

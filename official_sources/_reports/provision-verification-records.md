# Provision verification records — 2026-12-17

Scope: clauses cited by the selected implementation in this re-verification pass. “Located” means a clause string/structure was found in the local copy using `pdftotext -layout` for PDFs or text search for HTML; it is a locator check, not full source-quality review or proof of legal applicability. Dates below are review date. Document digests are SHA-256 of the exact local artifact. A full digest in this table identifies the artifact, not a digest/summary of the clause.

| Document ID | Version / artifact | Full document digest (SHA-256) | Clause summary (full scope of what was checked; not a verbatim transcription) | Page / provision | Implementation declaration | Interpretation assumptions | Review status / method | Review date |
|---|---|---|---|---|---|---|---|---|
| SBTI-NZ-1.1 | Corporate Net-Zero Standard v1.1 (2023) | `42a29a967c1b6c0695e33ab5f1526812650e85d9bc3a12509dd44e43e97a8457` | `pdftotext -layout -f 49 -l 50` locates C4 on printed p.49: relevant Scope 3 emissions ≥40% of total Scope 1–3 must be included in near-term targets; all relevant categories in long-term targets. C6 requires near-term and/or supplier/customer targets covering at least 67% of reported and excluded Scope 3; C7 requires long-term boundary ≥90%, with exclusions ≤10% (printed p.50). | pp.49–50, C4/C6/C7 | Existing SBTi target validation declares modeled checks; the located text supports the threshold/coverage declarations only and does not attest complete conformity. | Version is v1.1 (April 2023); any carry-forward to later SBTi editions is an interpretation requiring explicit edition comparison, not assumed here. | **Located, partial** — `pdftotext -layout` output `/tmp/esg_extract/sbti49-50.txt` lines 75–114 (printed pp.49–50); human visual/page and full source-quality review still required. | 2026-12-17 |
| IND-SEBI-BRSR-FORMAT-2021 | SEBI BRSR Format (2021) | `056f2e33aed0d29bceead3784d6353c64974b66bf1bb505441084ad5472eb2ee` | `pdftotext -layout` locates p.22 Essential Indicator 1: total electricity, fuel and other-source energy (A+B+C), energy intensity per rupee of turnover, and optional entity-selected metric; p.26–27 locates environmental-impact assessment details and compliance/non-compliance table, then Leadership Indicator 1 renewable/non-renewable energy break-out (A+B+C; D+E+F). | p.22; pp.26–27 | Existing BRSR module models selected reporting fields; located text supports field labels/structure only, not clause validation or completeness. | Edition/year is the 2021 format artifact; relationship to later BRSR circulars/recommendations is not a supersession claim and requires human comparison. | **Located, partial** — `pdftotext -layout -f 22 -l 22` and `-f 26 -l 27` (evidence: `/tmp/esg_extract/india22.txt` lines 1–30; `india26-27.txt` lines 1–55); printed-page/visual, completeness, and license review remain. | 2026-12-17 |
| PCAF-PartA-2022 | Global GHG Accounting and Reporting Standard, Part A, 2nd ed. (2022) | `ca60a5d6b4176b5653441b09074ea0d19dc64669214ef4c61e783c2177f2efe9` | Printed p.116 states financial institutions **shall use attribution by PPP-adjusted GDP for sovereign debt emissions**; the equation gives outstanding amounts / PPP-adjusted GDP × sovereign emissions, and production intensity is Production Emissions / PPP-adjusted GDP. | p.116 | PCAF sovereign denominator implementation references PPP-adjusted GDP; this supports the denominator rule but does not prove all implementation inputs or conformity. | 2nd edition (2022) is the cited artifact; no automatic carry-forward to another PCAF edition is assumed. | **Located, partial** — `pdftotext -layout -f 116 -l 116` evidence `/tmp/esg_extract/pcaf116.txt` lines 5–44, printed page marker line 62; table/visual, completeness and license review remain. | 2026-12-17 |
| EU-ESRS-2023 | Commission Delegated Regulation (EU) 2023/2772, enacted OJ text | `6ec2d176f65db389a9ff0f29c3dadd92dd9e40903a7e6126d234f3da3cdb37d6` | E1-6 §§53–55 and AR53(b)–(e)/AR54 concern gross Scope 1, 2, 3 and total GHG emissions disclosure, related methodology/disaggregation and reporting requirements; Appendix C lists E1-6 as a disclosure requirement. Locator only, not complete transcription. | pp.117–118 §§53–55, AR53/AR54; p.38 Appendix C | Existing E1-6 mapping is a selected disclosure-structure mapping, not a complete ESRS calculation/conformity claim. | Use enacted 2023/2772 together with later amending act; do not treat a consolidation as legal authority. | **Located, partial** — `pdftotext -layout`; table/printed page and full instrument quality audit remain. | 2026-12-17 |
| ESRS-amendment | Commission Delegated Regulation (EU) 2025/1416 | `d5a72faf2fb1c169c20baf89a6006b42f32d26ec2aa3a8787f6b88bab5e0c956` | Instrument title identifies amendment to 2023/2772 postponing application dates; specific affected obligations and effective/application dates not transcribed or independently provision-checked in this task. | 2025/1416; provision/page locator pending | No implementation behavior newly attested. | Amendment must be read with base act; title alone is insufficient to decide applicability. | **Pending partial** — searchable PDF; full provisions/page mapping and legal effect not reviewed. | 2026-12-17 |
| AE-ADX-ESG-2025 | ADX ESG Disclosure Guidance (June 2025) | `689db635c0a53c128e09322a2b9fe356c5acaeff2889df0311abbb76b9d26213` | E8.1 is located as total GHG emissions; requested E8.2 and its relationship to UAE Cabinet Resolution No.67 table not fully transcribed/verified. | p.24 E8.1–E8.2 requested; UAE Resolution 67 p.13 requested | Existing ADX mapping declares selected E8 disclosure fields; not full rule conformity. | E8.1 locator does not establish E8.2, UAE resolution applicability, or edition lineage. | **Partially located** — `pdftotext -layout` finds E8.1; printed-page/table alignment and Resolution 67 link remain pending. | 2026-12-17 |
| HKEX-APP-C2 | HKEX ESG Reporting Code, Appendix C2 current local HTML | `27fbcd7c45e0e21fb584dd3fa9609e582f261e9c69a1d29b76e76e5d99cc6240` | Part D ¶17 and Scope 3 text were found. Full exact scope of ¶¶16–18 and authenticated “current” version not verified. | Part D ¶¶16–18 | Existing HK mapping references C2 disclosures; no complete clause conformity claim. | HTML current snapshot/provenance and changes over time remain unresolved; paragraph numbers, not PDF pages, are applicable. | **Partially located** — local HTML text search; no `pdftotext` (not PDF); exact full clauses and completeness pending. | 2026-12-17 |
| GHG-CORP | GHG Protocol Corporate Standard, revised edition (2004) | `cfcda4dd20a0b0936b30e5e5c7c635c26efdfa770d29c1004f549bf082c0fe3c` | Requested Chapter 4 passage about minimum Scope 1 and Scope 2 accounting/reporting requirements not located in the targeted search; no clause summary asserted. | Ch.4 p.25 requested | Existing module cites minimum Scope 1/2 reporting; citation-to-text link not confirmed this round. | Edition/title match is not enough to establish exact page wording or applicability. | **Pending** — searchable PDF; targeted `pdftotext` phrase search incomplete. | 2026-12-17 |
| GHG-SCOPE3 | GHG Protocol Corporate Value Chain (Scope 3) Accounting and Reporting Standard (2011) | `c748e35216aedd90fff3dc580b233f37cbaf9e6cefd211c88e92965bded54b91` | Requested Table 5.4 and §§5.5, 6–9 not yet located/checked; title extracted is consistent with 2011 standard. No substantive clause summary asserted. | Table 5.4; §§5.5, 6–9 requested | Existing module references Scope 3 categories and guidance; its clause basis remains unverified here. | Edition/title consistency does not validate table text, page mapping, or individual category treatment. | **Pending** — title via text extraction; requested provisions not yet located by `pdftotext`; page/edition detail remains open. | 2026-12-17 |

## Tier-1 history classification (19 priority IDs)

These are ledger-level findings from `history-record-checks.csv`, not legal conclusions. Categories intentionally overlap: a record can have a version relation checked while still lacking historical source text and effective-date evidence. Counts below are per-record, not additive.

| Document ID | 已核对版本关系 | 尚缺历史文本 | 尚缺生效证据 |
|---|---|---|---|
| EU-ESRS-2023 | ✓ Same-ID enacted OJ row identified in history check (partial/current snapshot only) | ✓ Prior editions/complete lineage not established | ✓ Operative intervals/continuity not legally validated |
| GLOBAL-GRI-305 | — | ✓ | ✓ |
| GLOBAL-IFRS-S1S2 | — | ✓ Instrument identity/edition lineage unresolved | ✓ |
| US-SEC-CLIMATE-2024 | — | ✓ | ✓ Stay/litigation/status events not effective-date proof |
| US-CAL-SB253 | — | ✓ | ✓ |
| UK-FCA-SDR | ✓ Same-ID 2023 policy statement row identified in history check (live-link-only) | ✓ Historical normative text not obtained | ✓ Operative interval not verified |
| AU-ASIC-SR | — | ✓ | ✓ |
| CA-OSFI-B303 | — | ✓ | ✓ |
| CN-MOF-BASIC | — | ✓ | ✓ |
| HKEX-ESG-ISSB | — | ✓ | ✓ |
| IN-SEBI-BRSR | — | ✓ | ✓ |
| BR-CVM-193 | — | ✓ | ✓ |
| BR-CVM-244 | — | ✓ | ✓ |
| ZA-GFT | — | ✓ | ✓ |
| IND-SEBI-BRSR-CIRC-2023 | — | ✓ | ✓ |
| IND-SEBI-BRSR-FORMAT-2021 | — | ✓ | ✓ |
| IND-SEBI-BRSR-MEMO-2021 | — | ✓ | ✓ |
| IND-SEBI-BRSR-REC-2024 | — | ✓ | ✓ |
| GLOBAL-GHG-CORP | — | ✓ | ✓ |
| **Count** | **2** | **19** | **19** |

### Tier-1 evidence-stage counts (19 priority records)

These counts are deliberately separate stages and are not additive. They are computed from the current `history-record-checks.csv` IDs plus the provision/source register: **downloaded 1/19** (EU-ESRS-2023 has a downloaded OJ row; UK-FCA-SDR remains link-only), **targeted source text located 2/19** (EU-ESRS-2023 E1-6 and IND-SEBI-BRSR-FORMAT-2021 pp.22/26–27), **interpretation reviewed 0/19**, and **fully quality-reviewed 0/19**. “Located” is a text locator only; it does not establish version continuity, legal effect, or conformity. Conditions to advance a record are: obtain the authoritative artifact and digest, locate the cited provision with page/paragraph evidence, compare edition/amendment lineage, record a human interpretation review, then complete OCR/completeness/table/license and reuse checks.

“Version relation checked” means same-ID ledger relation identified, not supersession proved. The 19 records have no verified operative intervals sufficient to prove gap, overlap, or continuity. Related instruments/translations/consultations are not presumed successors.

## Separate status dimensions

Whole-ledger operational counts (721 rows; source of stable counts: `versions.csv` and `source-stats.md`), not interchangeable stages of review:

| Dimension | Count | Meaning / limitation |
|---|---:|---|
| Link-only (`official-live-link-only`) | 572 | Registry link only; not downloaded or located. |
| Downloaded (`downloaded`) | 98 | Local artifact exists; no implication it was text-located. |
| Located (targeted provision location evidenced in source review register this round) | 4 document records | PCAF p.116, ESRS E1-6, ADX E8.1, HK C2 ¶17. GHG Scope 3 title extraction is not a provision locator. This is a locator tally, not unique ledger-wide inventory. |
| Fully quality-reviewed | 0 | No complete-source OCR/completeness/table/license review is claimed. |

Additional ledger statuses are kept distinct: `history-not-complete` 43, `not-found` 6, `download-failed` 2. Stable statistics are generated reports; local run logs are not folded into these counts.

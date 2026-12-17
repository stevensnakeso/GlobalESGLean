# Source review status register (Group 12)

Status values: `reviewed-ok` means substantive content and all relevant quality/reuse checks completed; `review-required` means partial inspection but OCR/page/table/license or other review remains; `blocked` means only a failure/maintenance response was received and no normative source text was obtained. Unlisted source files remain `not-reviewed` (do not infer passing status).

| Source/version (relative path or ledger key) | OCR | Missing pages / completeness | Table alignment | HTML shell / maintenance | Distribution license | Alternative acquisition | Reviewer | Status | Notes |
|---|---|---|---|---|---|---|---|---|---|
| `SG-MAS-SD` — https://www.mas.gov.sg/regulation/sustainability-reporting; capture `official_sources/asia-pacific/SG/Singapore_MAS_Sustainability_Disclosures.html` | N/A (maintenance HTML) | No pagination; substantive instrument absent | N/A; no rule tables present | Yes — title “Maintenance”, body says service unavailable | Unknown | Identify exact MAS rule/version; locate direct circular/regulation or official gazette/publication page | p1-source-evidence | blocked | Repeated curl and web_fetch returned HTTP 200 but maintenance response; not archived as normative text. See download-failures-review.md. |
| `SG-MAS-SGX` — https://www.mas.gov.sg/publications/sustainability-report/2026/sustainability-report-2025-2026/a-climate-resilient-financial-sector/strategy; no valid local source file | N/A (maintenance HTML response) | No document pagination; exact rule not obtained | N/A; no rule tables present | Yes — title “Maintenance”, body contains maintenance marker | Unknown | Identify exact MAS/SGX listing or supervisory instrument and edition; retrieve direct official source | p1-source-evidence | blocked | Repeat curl (853,815 bytes) and web_fetch returned maintenance template. Do not use generic publication path as instrument evidence. See download-failures-review.md. |
| `JP-MOE-GF` / 2020, `official_sources/asia-pacific/JP/JP-MOE-GF_2020.pdf` | Not performed; searchable text present on pages 1–3 | `pdfinfo` reports 92 pages, 7,860,066 bytes; PDF structure valid; no per-page visual audit | Not reviewed across all 92 pages | N/A | Unknown; confirm terms before redistribution | Official direct PDF endpoint `https://www.env.go.jp/content/000042340.pdf` (retrieval verified) | p1-source-evidence | review-required | Title and substantive foreword/body text extracted with pdftotext; complete PDF digest registered. OCR, pagination-by-content, tables, license, and alternatives still require human review. |
| `EU-ESRS-2023` / enacted OJ, `official_sources/europe/EU/OJ%3AL_202302772%3AEN%3ATXT.pdf` | Not performed; searchable text present in extracted opening pages | `pdfinfo` 284 pages, 6,104,209 bytes; no per-page audit | Not reviewed | N/A | Unknown; verify EUR-Lex reuse terms/repository policy | Authentic OJ PDF source; compare with EUR-Lex original where needed | p1-source-evidence | review-required | `pdfinfo` and pages 1–2 text checked; title is Commission Delegated Regulation (EU) 2023/2772. Full annex/page completeness and tables not audited. |
| `EU-ESRS` / consolidated 2025-01-01, `official_sources/europe/EU/history/ESRS_consolidated_2025-01-01_en.pdf` | Not performed; searchable text present on page 1 | `pdfinfo` 338 pages, 3,705,813 bytes; no per-page audit | Not reviewed | N/A | Unknown; verify EUR-Lex reuse terms/repository policy | Compare against authentic underlying OJ acts; consolidated notice says documentation tool only | p1-source-evidence | review-required | Page 1 identifies 2025-01-01 consolidation and explicitly says the text is purely a documentation tool, has no legal effect, and authentic acts are OJ publications. Do not treat as authentic standalone legal text. |
| `EU-ESRS` / 2025/1416 amendment, `official_sources/europe/EU/history/ESRS-amendment_2025-1416_en.pdf` | Not performed; searchable text present on page 1 | `pdfinfo` 10 pages, 534,539 bytes; no per-page audit | Not reviewed | N/A | Unknown; verify OJ reuse terms/repository policy | Official OJ-format source; verify against EUR-Lex publication | p1-source-evidence | review-required | Page 1 title identifies Commission Delegated Regulation (EU) 2025/1416 (postponement of application dates); content inspected only on page 1, no full-page/table audit. |

## Honest status tally (2026-12-17)

**Per-source quality-review register (6 inspected entries):** completed/reviewed-ok **0**; pending further review (`review-required`) **4**; blocked (`blocked`) **2**. The four PDFs have successful retrieval and targeted structural/title/text checks but are not declared fully reviewed because OCR/visual page audit, table layout, and licensing remain open. The two MAS records have only maintenance/error evidence, not normative text.

**Whole version-ledger operational state (721 rows, separate from quality-review register):** completed for all review dimensions **0**; pending/not fully reviewed **713** (`downloaded` 98 + `official-live-link-only` 572 + `history-not-complete` 43); blocked **8** (`download-failed` 2 + `not-found` 6). The 6 not-found items are separately evidenced in `not-found-review.md`; they concern unverified/misidentified standalone instruments, not necessarily failed URLs. Counts do not claim all 713 pending sources were inspected. A downloaded status is not a substitute for full quality/license review.

## Provision-support verification (2026-12-17, round 2)

Verification of the sources that directly support the current rules, as requested by the
re-verification plan ("先核对直接支撑本轮规则的版本和条款，再处理 19 条第一优先级历史记录").
Registration ≠ text verification; statuses below reflect what was actually checked.

| Source | Edition/size verified | Cited provisions located (pdftotext) | Status | Notes |
|---|---|---|---|---|
| SBTi Corporate Net-Zero Standard v1.1 (`global/SBTi/..._v1.1_2023.pdf`) | Yes; 63 pp | C4 (40% near-term), C6 (67% near-term scope 3), C7 (90% long-term + 10% exclusion cap) at printed pp.49–50 | review-required | Provisions located; full-page/OCR/license audit open |
| SEBI BRSR Format 2021 (`asia-pacific/IN/...Format_2021.pdf`) | Yes; 35 pp | Part B Leadership Indicator 1 (p.26: Joules-or-multiples, A+B+C renewable totals); comparison Q6 p.20 / Q4 p.24 | review-required | Specific English phrase searches did not independently match; printed-page spot-check pending |
| PCAF Part A 2nd ed. 2022 (`global/PCAF/...PartA_Second_Edition_2022.pdf`) | Yes; 151 pp, title matches | p.116 sovereign PPP-adjusted GDP located in extracted text; footnote 215 defines PPP | review-required | Located; full audit open |
| ESRS OJ (EU) 2023/2772 (`europe/EU/OJ...202302772...pdf`) | Yes; 284 pp, title matches | E1-6 §§53–55, AR53(b)–(e)/AR54 located (pp.117–118 of extracted text); Appendix C E1-6 p.38 | review-required | Legal authority is the OJ base + amendment; the 2025-01-01 consolidation is documentation-only (see row above) |
| ESRS amendment (EU) 2025/1416 (`europe/EU/history/...`) | Yes; 10 pp, title matches | Phase-in postponement confirmed | review-required | Page-1 check + content inspection only |
| EU Taxonomy 2020/852 + 2021/2178 (HTML captures) | Files exist; text present | Article 3 / Article 8 cited from local HTML | review-required | Edition/date provenance not independently verified (head-only capture caveat) |
| ADX ESG Disclosure Guidance 2025 (`middle-east/AE/...`) | Yes; 40 pp | E8.1 located; UAE Cabinet Resolution 67 table p.13 cited | review-required | Provisions located; audit open |
| GHG Protocol Corporate Standard (`global/GHG_Protocol/...`) | Yes; 116 pp | Chapter 4 p.25 cited but exact wording not yet located | review-required | Chapter 4 p.25 needs a separate located check |
| GHG Protocol Scope 3 Standard (`global/GHG_Protocol/...Scope_3...`) | Yes; 152 pp | 2011 edition Table 5.4 / §§5.5–6–9 category model cited | review-required | Category-model basis recorded; audit open |
| HKEX Appendix C2 current (HTML) | File exists | Part D ¶¶16–18; paragraph 17 located | review-required | HTML copy; edition/date not independently verified |

### Tier-1 history records (19)

Overlap/gap/supersession checks performed only where the ledger or available text permits;
records lacking established effective/invalidation dates remain **unresolved** by design
(see `history-record-checks.csv` tier columns). Registration ≠ original-text verification.

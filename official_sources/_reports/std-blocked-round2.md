# Standard blocked round 2 — collection findings

## Method
Compared target identifiers and URLs against `versions.csv`; searched official sources and verified findings using web search result text. PCAF/SBTi pages remain access-challenged in the existing registry. No browser/WebDriver session was initiated in this pass, so no downloads are claimed and no local file hashes are supplied. Existing `history-not-complete` rows point to already-catalogued documents and contain no specific evidence of missing versions; treated as mirrored/no action.

## Blocked standards
- **PCAF-Global-Standard-2022** — Official standard landing page (versions.csv URL); prior 403 challenge; not downloaded. Conclusion: unresolved fetch; retain not-found/download-failed until browser fetch verifies PDF.
- **SBTi-Net-Zero-Standard-v1** — Official standard PDF URL; prior access challenge. A September 2021 public-consultation manual/criteria PDF was discoverable, but not established as the final issued version. Conclusion: unresolved; do not substitute consultation draft.

## Group D history-not-complete
GLOBAL-GRI-305, GLOBAL-GRI-1, GLOBAL-GHG-CORP, GLOBAL-IFRS-S1S2, UK-FCA-SDR, AU-ASIC-SR, CA-OSFI-B303, ZA-GFT, and all four IND-SEBI-BRSR entries already have catalogue records and/or local-file references. Their notes say historical coverage is incomplete but name no specific absent instrument; no further fetch was justified in this pass.

## Group B not-found review
- **UK-Taxonomy:** no adopted taxonomy: government consultation response says it should not be part of the sustainable-finance framework. Closest official material: consultation outcome / UK SRS. Suggested status `not-found`.
- **Netherlands-ESG:** no standalone national framework identified; closest formal requirements are EU CSRD/ESRS and Dutch implementation. Suggested `not-found` for this generic entry.
- **Sweden-ESG:** no single standalone general framework identified; closest EU CSRD/ESRS; state-owned-enterprise obligations are narrower. Suggested `not-found`.
- **Finland-ESG:** no distinct national standard; Accounting Act incorporates CSRD-aligned sustainability reporting. Suggested `official-live-link-only` to Finlex statute.
- **Russia-ESG:** contrary to the not-found description, Bank of Russia has an official sustainability XBRL taxonomy v7.5.1.0; voluntary 2025 and mandatory 2026 for covered issuers. Suggested `official-live-link-only`; update source URL to taxonomy page.
- **Ukraine-ESG:** no standalone issued framework verified; NSSMC/IFC reporting guidance is under development. Suggested `not-found`, notes should state closest official material is NSSMC roadmap/guidance development.
- **US_OR_ESG:** cited SB 543 is unrelated (polystyrene); no standalone Oregon ESG disclosure act verified. Closest official reporting regime located is Oregon building energy reporting, not ESG. Suggested `not-found`.
- **US_NJ_ESG:** cited S2814 is a STEM fellowship bill, unrelated. No statewide ESG framework verified. Suggested `not-found`.
- **BR_CVM_244:** this is a real CVM Resolution 244/2026; official CVM news says it amends CVM 193, restoring voluntary sustainability disclosure standards use. Suggested `official-live-link-only` pending direct resolution text capture.

## Fetch status
No files downloaded in this pass; therefore zero successful downloads and no SHA-256 verification. The CSV contains 23 target rows (2 blocked, 12 Group D, 9 Group B) and records the investigated conclusions.


## Follow-up browser-assisted fetch (2026-12-15)

- **PCAF-Global-Standard-2022 — downloaded.** Firefox headless session navigated the official standard landing page, source exposed official PDF link `https://carbonaccountingfinancials.com/files/downloads/PCAF-Global-GHG-Standard.pdf`. Retrieved PDF (non-empty, `%PDF-1.7`); text identifies “Part A, Second edition, December 2022”. SHA-256: `ca60a5d6b4176b5653441b09074ea0d19dc64669214ef4c61e783c2177f2efe9`. The guessed `...2022.pdf` direct URL returned 404; official linked document is the correct v2022 source.
- **SBTi-Net-Zero-Standard-v1 — downloaded.** Firefox headless direct navigation to requested `Net-Zero-Standard.pdf` succeeded and saved a valid PDF (`pdfjs.disabled=true`), SHA-256 `883b048989ff8e738d4b40f4595652c9e02a0bfff7df6fd5f6e9343e417533fd`; inspection shows that mutable endpoint now serves v1.3.2 (November 2026), NOT v1.0. Search identified the official archived SBTi `Legacy_Net-Zero-Standard_v1.1.pdf`, retrieved separately (SHA-256 `42a29a967c1b6c0695e33ab5f1526812650e85d9bc3a12509dd44e43e97a8457`). Its version-history section documents v1.0 release on 28 Oct 2021 and effective period through 10 Apr 2023. The exact historic v1.0 document PDF itself was not found as an SBTi-hosted URL; the earlier public-consultation draft is not treated as final.
- **BR_CVM_244 — official release HTML downloaded; resolution PDF direct attempt blocked.** Official CVM PDF URL `https://conteudo.cvm.gov.br/cvm_institucional/legislacao/resolucoes/anexos/200/resol244.pdf` returned HTTP 403; canonical resolution HTML endpoint also returned 403. Downloaded official CVM announcement page successfully; it confirms Resolution 244/2026. CSV status `downloaded` refers to this official announcement HTML, not the inaccessible resolution PDF.
- **Russia-ESG — taxonomy page downloaded as HTML.** Official Bank of Russia taxonomy page fetched (non-empty); confirms version 7.5.1.0, voluntary for 2025 and mandatory for covered issuers from 2026.

Validation: the three PDFs were checked for `%PDF` signatures and non-zero size; Russia taxonomy and CVM announcement HTML are non-empty. Local file paths and SHA-256 hashes are recorded in the fragment CSV.

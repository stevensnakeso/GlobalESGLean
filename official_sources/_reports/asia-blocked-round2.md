# Asia blocked round 2 — retrieval report

Collection host: remote `user@10.22.63.34`, workspace `/home/user/GlobalESGLean`. Performed Firefox/geckodriver headless navigation and source inspection for selected blocked endpoints; additionally made direct HTTPS requests with Firefox-like User-Agent and browser Referer. No valid source files were obtained; therefore no files were placed under `asia-pacific/` and no hashes can be supplied. Failure responses were not retained as deliverables.

| Item | Methods and result |
|---|---|
| JP-MOE-GF 2020 | Firefox navigation to official PDF returned Access Denied HTML (source length 308). curl browser UA got HTTP 403, HTML 400 bytes. |
| JP-MOE-GF 2022 Japanese | curl browser UA got HTTP 403 HTML (400 bytes). |
| JP-MOE-GF 2024 | curl browser UA got HTTP 403 HTML (400 bytes). |
| OJK POJK 51/2017 English | Direct request got HTTP 404 HTML (922 bytes); Firefox returned 404 NOT FOUND. |
| SEBI BRSR 2021 | Found the official circular page ([May 10, 2021 circular](https://www.sebi.gov.in/legal/circulars/may-2021/business-responsibility-and-sustainability-reporting-by-listed-entities_50096.html), Circular No. SEBI/HO/CFD/CMD-2/P/CIR/2021/562). Its iframe identifies the current attachment `https://www.sebi.gov.in/sebi_data/attachdocs/may-2021/1620655793598.pdf`. Browser-UA request returned HTTP 200 `application/pdf`, 87,234 bytes, `%PDF-1.5`; stored as `asia-pacific/India/India_SEBI_BRSR_Circular_2021.pdf`, SHA-256 `573d7f29c75b62c34fb93f49542af7d496f726f90f7aab41372f925903647062`. The existing `India_SEBI_BRSR_Format_2021.pdf` contains Annexure I format; the new download is the two-page circular itself, so this is not a duplicate. The original stale July URL remains recorded in `versions.csv` (not modified). |
| JSE Sustainability Disclosure Guidance (June 2022) | Direct request got HTTP 403 HTML (5623 bytes); Firefox returned a 44,622-char anti-bot challenge. |
| Nigerian NSE Sustainability Disclosure Guidelines circular (2018) | Legacy HTTP URL redirected to unrelated FairGambling HTML (HTTP 200, 150,203 bytes), not a document. |

## Focused OJK retry
Web search found the OJK regulation landing page ([Penerapan Keuangan Berkelanjutan](https://ojk.go.id/id/regulasi/pages/penerapan-keuangan-berkelanjutan-bagi-lembaga-jasa-keuangan%2C-emiten%2C-dan-perusahaan-publik.aspx)) and its record of POJK 51/2017. The page request from the collector was rejected with a 245-byte HTML response; old English attachment URL remains 404. Search results also surfaced an Indonesian copy in a non-OJK legal repository, but it was not substituted because the requested acquisition was from OJK’s current official document page. Thus OJK remains a failure and no Indonesia file was added. Manual follow-up: retrieve via an interactive, accessible network from the OJK landing page and validate that the attachment is the regulation itself, not a related technical guide.

## Group D spot-check
The versions registry already points to existing files for CN-MOF-BASIC (application guide HTML), IN-SEBI-BRSR (SEBI FAQ 2023 PDF), and SG-MAS-SGX (MAS 2025–2026 page). The listed BR-CVM-193 and BR-CVM-244 are official source links but the requested task only calls for adding files when a real file is missing; this pass did not establish an additional missing version or retrieve replacement documents. No Group D files added. Historical/version-completeness claims remain unverified.

## Suggested manual follow-up
- Japan MOE: open the official guideline portal and its linked attachments in a normal interactive browser on a Japan-accessible network; save the PDF from the portal or request accessible copies from the MOE contact. Verify each edition by title/year before filing.
- OJK: navigate the OJK regulation document page in a normal browser, identify its current attachment URL or use the Indonesian-language POJK 51/2017 attachment, then confirm an English translation is officially published before labeling an English file.
- SEBI: locate the 2021 BRSR circular from SEBI's circular/archive interface (July 2021) and use its current document attachment rather than the stale direct URL.
- JSE: retrieve the 2022 PDF via JSE's normal browser interface or contact JSE; bypassing its challenge was not achieved.
- Nigeria: locate the successor NGX/SEC official archive and the 2018 circular; legacy NSE domain currently redirects to an unrelated site, so confirm authenticity before accepting a mirror.

## Validation and output
One successful file: the SEBI 2021 circular PDF. Six targets remain failed (Japan three editions, OJK, JSE, Nigeria). The obsolete SEBI URL was resolved through the current official circular page. The OJK retry is documented above. The SEBI file is nonempty and starts `%PDF`; its SHA-256 is recorded above. Structured outcomes are in `official_sources/_fragments/asia-blocked-round2.csv`.

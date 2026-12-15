# Official ESG Sources and Version Archive

This is a **versioned, best-effort archive of the documents currently indexed in this repository**, not an exhaustive archive of every ESG law or every historical edition worldwide. For each captured edition, retain the official source URL, local path where retrieval succeeded, and checksum. Live regulator/standard-setter sources remain authoritative. The per-edition ledger is [`versions.csv`](versions.csv).

## Archive contents

- `versions.csv` — available editions, applicability/effective periods, source URLs and retrieval status.
- `SHA256SUMS.txt` — checksums for locally mirrored source documents.
- `asia-pacific/Hong_Kong/` — Hong Kong rule materials and guidance.
- `asia-pacific/Hong_Kong/history/` — older HKEX ESG review papers and captured Appendix C2 snapshot.
- `asia-pacific/India/history/` — SEBI BRSR Core industry standards and version-specific materials.
- `eu/history/` — reserved for EUR-Lex consolidated editions and amendments; direct fetches were blocked in this environment.
- `global/GRI/history/` — superseded GRI 305 and approved GRI 102 climate standard material.
- `global/GHG_Protocol/history/` — revision-process documents.

## Version coverage captured in this pass

- **Hong Kong:** HKEX 2015 and 2019 ESG consultation/conclusion materials; archived Appendix C2 in Traditional Chinese for the period 2023-12-31 to 2024-12-31; HKEX 2024 climate consultation conclusions and implementation guidance; HKFRS/ISSB materials; policy roadmap; local building GHG guide. The live English Appendix C2 and other historical snapshots are referenced in `versions.csv`; some were not downloadable because of the HKEX rule subdomain's certificate chain.
- **India:** 2021 BRSR format, 2023 BRSR Core circular and FAQ, 2024 expert recommendations, and the 2024 Industry Standards on Reporting of BRSR Core.
- **EU:** original ESRS delegated regulation and later 2025/1416 amendment are recorded; EUR-Lex returned HTTP 202 / zero-byte responses to automated requests in this environment. Use its official live/consolidated pages and the status notes in `versions.csv`.
- **GRI:** downloaded GRI 305: Emissions 2016 English and Chinese versions plus the GSSB-approved GRI 102: Climate Change 2025 text and an earlier approval-stage draft. GRI 102 takes effect on 2027-01-01; GRI 305 disclosures 305-1 through 305-5 are superseded then.
- **GHG Protocol:** Corporate Standard, Scope 3 Standard, Scope 2 Guidance and the 2024 Scope 2 revision framework are included. The revision framework is not itself a new standard.
- **Other jurisdictions:** the seed registry has official links for US/California, UK, Australia, Canada, China, Japan, Singapore, Brazil and South Africa. Historical-version completeness is not established for those sources; see their rows in `versions.csv`.

## Retrieval limitations and integrity

A request for “all files and all versions” cannot be guaranteed from this seed corpus: some issuing bodies provide only a changing live rule page, some source editions are superseded without a public archive, and some file servers rejected automated requests. These cases are marked `official-live-link-only`, `download-failed`, or `blocked-http-202` rather than silently treated as complete. Do not bypass TLS validation or copy copyrighted standards that are not authorized for redistribution.

Checksums are generated for every captured source artifact. File names encode document/version where known. Original names and effective dates should be retained when adding further editions.

# Official-source storage and release strategy

## Inventory and policy

At the 2026-12-17 inspection, `official_sources/` occupies **288 MiB** reported by `du -sh` (288M). By top-level folder: asia-pacific 125M; global 100M; europe 30M; north-america 7.7M; middle-east 9.2M; africa 7.7M; latin-america 448K; `_extracted` 2.1M; `_reports` 5.6M; `_fragments` 288K; `_certs` 172K; metadata files are small. Largest individual artifacts observed include Hong Kong HKEX FAQ PDFs (41.9 MB English/Chinese pair), TNFD Recommendations (24.1 MB), Japan MOE 2024 (18.6 MB), PCAF Part A (10.7 MB), and GHG Scope 3 (6.2 MB). These are byte sizes from `find`; Git/du units can vary.

Keep source metadata, checksums, retrieval reports, text authored by this project, and legally distributable source snapshots in version control. The current archive README explicitly cautions not to bypass TLS validation or copy copyrighted standards without redistribution rights. `versions.csv` is the canonical ledger; `_fragments` and `_reports` preserve collection provenance. Avoid committing generated duplicates or further extracted derivatives without a reproducibility and licensing reason.

## Source families and distribution conditions

The ledger and repository identify issuers/URLs, but do **not** establish a blanket license for redistribution. Treat every third-party artifact as rights-restricted unless an explicit license or public-domain/legal-text basis is documented per item:

| Source family / examples | Distribution position | If file cannot be redistributed |
|---|---|---|
| Official legislation/regulatory material: EU EUR-Lex instruments, regulator circulars/guidance (SEBI, SEC, HKEX, OSFI, etc.) | Terms vary by issuer, database, jurisdiction, and document. Verify the page's reuse/copyright terms; official availability alone is not a blanket license. | Store canonical regulator URL, title/date/version, access date and checksum if permissible; link to official live text. |
| Standards bodies: GRI, GHG Protocol/WRI-WBCSD, SBTi, PCAF, TNFD/TCFD | Commonly copyrighted or subject to terms of use; do not redistribute source PDFs absent explicit permission. | Link to publisher download/landing page; retain citation, section/page locator and checksum of authorized local copy only. |
| Issuer/exchange guidance and reports: HKEX, JSE, NSE, DFM/ADX, Japan MOE | Terms vary and some files may include third-party content; check issuer terms and embedded notices. | Record official URL and retrieval/status in ledger; reviewers fetch the document directly. |
| International reference datasets (e.g. UN M49) and third-party catalogs | Determine the dataset's specific license/attribution requirements rather than assuming unrestricted reuse. | Link to source and keep only license-compliant derived metadata. |

For each mirrored file, add a rights status (`redistributable`, `link-only`, `permission-required`, `unclear`) and the governing URL/notice to the ledger or release inventory before publishing a binary distribution. If rights are unclear, default to **link-only**. Do not include source PDFs in package releases, generated archives, or mirrors merely because they are present in Git.

## Storage and publishing

Separate software release artifacts from source-document archive. Ship Lean code, citations, metadata, checksums and retrieval instructions by default. Publish authorized source files in a separately versioned optional archive only after rights review. Preserve immutable checksums and never silently replace a mutable official URL's previously captured edition. For non-redistributable texts, users retrieve from issuer-hosted URLs; provide fallback official landing pages and exact provision locators. No proxy or circumvention of access controls is endorsed.

This inventory is a point-in-time storage plan, not legal advice or a completed item-by-item license audit. See `official_sources/README.md`, `versions.csv`, and `MANUAL_COLLECTION_CHECKLIST.md` for the underlying source status.

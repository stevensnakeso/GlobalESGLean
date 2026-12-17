# Official-live-link-only triage (2026-12-17)

## Verified count and meaning

Current `versions.csv`: 572 rows with `status=official-live-link-only` (of 721). This is a permissible state for records where the official source is a dynamic portal or download is blocked, but it is not proof that the linked page is the exact normative text or that the content was checked recently. The large number reflects significant scope-discovery work; do not bulk-download or promote every portal as an instrument.

## Prioritization batches

**Batch 1 — formalization / high-impact instruments.** First establish a specific source and version for records used by Lean modules: EU ESRS, SEC climate rule/status, HKEX Appendix C2 and HK climate materials, India BRSR, GHG Protocol, GRI, PCAF, TCFD, SBTi, IFRS S1/S2. Check current version, amendments, effective dates and litigation/stay status before labeling operative. Dynamic standard navigators may remain link-only if their text is licensed or session-gated; capture bibliographic edition and verification event.

**Batch 2 — mandatory local laws and regulators.** Priority by jurisdictional coverage and legal force: national legislation/regulator circulars; listed-issuer exchange rules; supervisory climate-risk requirements; formally adopted taxonomies. Examples already visible in the ledger include China MOF/exchange sources, Japan MOE/FSA/TSE, Korea, Singapore MAS/SGX, India SEBI, Australia ASIC/ASX/XRB, UK FCA/UK SRS, EU member-state implementation, SEC/CARB, OSFI/CSA, Brazil CVM, and South Africa. Process one jurisdiction/instrument at a time, resolving portal records into exact documents where possible.

**Batch 3 — voluntary guidance, announcements and lower-impact portals.** International voluntary principles and historical guidance (ICMA, CDSB, TNFD beta, SASB historical standards, announcements), then general coverage portals and records whose notes explicitly require manual research. Keep announcements/consultations distinct from requirements.

This prioritization uses regulatory relevance and recognizable Lean-module use, not a fully enumerated module-reference join. A search of Lean source confirms use of HKEX C2/climate, India BRSR, GHG and GRI. The ledgers do not contain a reliable module-to-row mapping for all 572, so do not claim a comprehensive frequency ranking.

## Archiving policy

Archive only when all apply: (1) source is official and exact instrument/version identified; (2) permitted terms/license and repository policy allow redistribution; (3) the file is a complete readable native publication (PDF/HTML/etc.), not a maintenance page, login shell, truncated response or general portal; (4) title, issuer, date, language, pagination/structure and effective period are checked; (5) SHA-256 and stable local path are recorded; (6) accessibility/format allows reproducible review. If archiving is prohibited, link-only is acceptable with bibliographic data and verification history. If a portal is not an exact document, keep it as a discovery record, not a claim that the underlying rule was verified. Never replace normative source with a consultation, FAQ, press release, unofficial mirror or maintenance page.

## Proposed ledger schema change for sibling/lead

Do not rewrite current rows until schema migration is coordinated. Append these columns to `versions.csv`:

- `last_verified_at` — ISO 8601 timestamp with explicit offset or `Z` (e.g. `2026-12-17T10:42:45+08:00`); blank means not yet checked. For this review, actual probe time was 2026-12-17 local Asia/Shanghai, with minute/second not captured consistently; don't backfill an invented timestamp.
- `change_indicator` — controlled value `unchanged`, `content_changed`, `availability_changed`, `redirected`, `unavailable`, `not_checked`; compare source content identity/hash where feasible. For dynamic pages without stable bytes, record `not_checked` or availability only, not unchanged.
- `change_details` (recommended) — concise evidence such as prior/current HTTP status, title, ETag/Last-Modified, hash, redirect target, or manual comparison method.

The current CSV has two malformed final records (physical lines 720–721): the `valid_or_effective_to` cell contains issuer, issuer contains URL, URL contains local path, local_file contains `downloaded`, and `status` contains the instrument description/hash; `notes` is empty. These are ESRS 2023 and SFDR 2019 OJ texts and must not be counted as live-link-only rows. Exact repair recommendation for sibling: move `European Commission` / `European Parliament and Council` to `issuer`, their existing EUR-Lex URLs to `official_source_url`, existing PDF paths to `local_file`, set `valid_or_effective_to` blank (or verified date), set `status=downloaded`, and move the complete enacted-text/hash description into `notes`; preserve the existing `version_or_period` and `valid_or_effective_from`. Confirm PDF hashes/files before applying.

For future checks, set `last_verified_at` and `change_indicator` together. A hash/ETag change is a review trigger, not by itself proof of normative amendment; substantive comparison and effective-date review is required. Preserve prior verification events in version control/a separate append-only audit log rather than overwriting evidence. Keep existing status semantics: link-only is distinct from download-failed and not-found.

## Exact sibling action

Schema-only recommendation; no individual rows edited here (sibling owns CSV). Apply the three columns above consistently. For high-priority rows, first populate `last_verified_at` at actual verification and set `change_indicator` accurately; leave uninspected 572 rows blank/`not_checked`. Don't stamp all rows with this review date without per-row evidence.

## Human decisions

Confirm repository/archive license policy; whether schema columns are acceptable or a separate verification-event table is preferred; define what counts as “usage frequency” in code; and whether sampled batches should be capped per release. No row-level date or status promotion is justified solely from this triage.


## India and Singapore HTML body inspection (2026-12-17)

Inspected the local HTML bodies with a script that omitted `script` and `style` contents, counted visible text words, and recorded document titles/markers:

| Local capture | Title / visible text | Classification | Evidence |
|---|---|---|---|
| `asia-pacific/IN/India_SEBI_BRSR_Core_Circular_2023.html` | “SEBI \| BRSR Core - Framework for assurance and ESG disclosures for value chain”; 53 visible words | Official circular landing-page mirror/metadata, not substantive circular text | Contains SEBI navigation and title/date `Jul 12, 2023`, circular no. `SEBI/HO/CFD/CFD-SEC-2/P/CIR/2023/122`, and repeats title; no operative paragraphs or document body in visible HTML. No 404/dead-page text. The corresponding PDF is separately mirrored in the archive. |
| `asia-pacific/IN/history/SEBI_BRSR_Core_Industry_Standards_2024.html` | “SEBI \| Industry Standards on Reporting of BRSR Core”; 38 visible words | Official circular landing-page mirror/metadata, not substantive standards text | Contains title, date `Dec 20, 2024`, circular no. `SEBI/HO/CFD/CFD-PoD-1/P/CIR/2024/177`, and repeats title; no substantive standard body. No 404/dead-page text. Its separately mirrored PDF is a pointer document (~312 words per prior conversion report), not the missing substantive industry standards. |
| `asia-pacific/SG/Singapore_MAS_Sustainability_Disclosures.html` | “Maintenance”; 92 visible words | Dead/unavailable service page, not a mirror of normative text | Visible body says “Sorry, this service is currently unavailable” and requests retry/contact, followed by MAS/site footer. No instrument title, regulatory clauses, or substantive disclosure text. This matches a maintenance/error capture, not a dead link proven by HTTP status. |

The two SEBI HTML captures are therefore official metadata/landing-page mirrors (the PDFs are their separate content artifacts); neither HTML file itself contains the circular/standard text. The MAS HTML is an unavailable page and should remain auxiliary/non-normative, not count as a captured instrument.

## SHA-256 prefix cross-reference

`official_sources/hashes.csv` is the normalized digest sidecar (`document_id,sha256_full,local_file,notes_sha_reference`). It consolidates digest values previously embedded in `versions.csv` notes and entries from `SHA256SUMS.txt`; checksum-ledger-only records may have blank `document_id`. The reproducible verifier is `tools/verify_hash_prefixes.py`. Run from repository root with `python3 tools/verify_hash_prefixes.py`; on 2026-12-17 it passed: all 54 SHA-256 prefixes cited in Lean files resolved to exactly one of 88 distinct full digests represented in the sidecar (119 source rows). The sidecar is an index; `SHA256SUMS.txt` remains the integrity check for captured files.


## Group 12 record-level history interval triage (2026-12-17)

Added `official_sources/_reports/history-record-checks.csv`, one record per all 43 `history-not-complete` rows. Each row lists the relation family checked, same-ID rows in the edition ledger, a gap/overlap/supersession finding, and a tiered action. Counts: Tier 1 = 19, Tier 2 = 13, Tier 3 = 11. The audit is deliberately conservative: most seed rows have no effective-from/to interval; same-ID row lookup can identify parallel/current snapshots but cannot establish legal continuity. Where intervals and repeal dates are not source-verified, the result says no gap/overlap/supersession can yet be asserted and action is to retrieve exact predecessor/successor evidence before setting dates. Paired language versions, consultation outcomes and guidance are explicitly marked related, not assumed to be supersession.

## Group 12 link-only batch register (2026-12-17)

Added `official_sources/link-only-register.csv` with one row per all 572 `official-live-link-only` version records. Every row includes official URL, priority batch, triage registration timestamp `2026-12-17T12:10:53+08:00`, a separate source-verification timestamp (blank because no endpoint/content check was made for these 572 records), `change_status=not_checked`, evidence scope and archive decision. Batch priorities follow the existing triage plan: Batch 1 = 17 formalization/high-impact records; Batch 2 = 223 mandatory/local regulator/exchange candidates; Batch 3 = 332 voluntary, announcement and broad discovery/coverage entries. All default to retain link-only; archive is deferred until an exact complete source, source identity and redistribution license are established. The timestamp is a batch-registration event, not a false assertion of source verification or unchanged content.

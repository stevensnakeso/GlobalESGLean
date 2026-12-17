# Not-found review and registry procedure (2026-12-17)

## Verified count / separation

Current `versions.csv` contains 6 rows with `status=not-found`, distinct from 3 `download-failed` rows. `not-found` means an investigation did not verify the asserted standalone framework/instrument; it does not mean a URL could not be downloaded. `download-failed` means an identified candidate source could not be validly captured. Do not merge, rename, or count the six as download failures.

| ID | Existing investigation conclusion in versions.csv | Re-check condition / disposition |
|---|---|---|
| `UK-Taxonomy` | 2025-07-15 consultation outcome concludes a taxonomy would not be effective / not adopted. | Recheck only if UK Government issues a new policy decision, draft consultation or formal taxonomy; keep outcome source/date and do not represent a non-adopted taxonomy as a binding instrument. |
| `Netherlands-ESG` | No standalone national ESG framework verified; EU CSRD/ESRS applies. | Reopen if Dutch law/regulator issues a national instrument exceeding or supplementing EU duties; search official Gazette and regulator, distinguish transposition from standalone framework. |
| `Sweden-ESG` | No standalone all-company framework verified; CSRD/ESRS applies; SOE obligations exist. | Reopen for new statutory/regulatory requirements or changes to state-owned-enterprise reporting; keep scope-qualified conclusion. |
| `Ukraine-ESG` | NSSMC/IFC materials describe guidance under development, not an issued instrument. | Reopen when a formally issued Ukrainian rule/guidance appears in NSSMC or official gazette; record issuance vs proposal distinctly. |
| `US_OR_ESG` | Oregon SB 543 is polystyrene/foodware, not ESG; no standalone Oregon ESG disclosure law verified. | Reopen on a new Oregon climate/ESG reporting bill enacted or regulator rule; preserve bill identity mismatch evidence and search official legislature/regulator. |
| `US_NJ_ESG` | New Jersey S2814 is STEM fellowship bill; no comprehensive NJ ESG law verified; sectoral disclosure only. | Reopen on enacted comprehensive instrument or regulator/exchange mandate; preserve bill mismatch and identify any sectoral duties separately. |

These are investigation conclusions as represented in the current ledger, not a fresh exhaustive jurisdictional legal opinion. Maintain source URLs and dated notes; if evidence changes, add a corrected dated review rather than silently deleting the old conclusion.

## Registry as seed table

`registry.csv` (36 data rows; columns currently `id,jurisdiction,region,issuer,title,document_type,status_or_scope,language,official_url,local_file,notes`) is a discovery/seed table: one row identifies a candidate source/document family and the initial official entry point. It is not the edition-level version inventory. `versions.csv` is the operational edition table (currently 721 data rows), with one row per identified edition/period/source and status/local-file linkage. Linkage must use a stable identifier, not title or URL fuzzy matching.

Recommended procedure: (1) add/update a registry seed entry when discovering a candidate, retaining provenance and scope; (2) confirm the exact issuer, document title/type, official URL and jurisdiction; (3) create a `versions.csv` row for each actual edition with stable `document_id`, precise version/period, publication/effective dates, status, exact official URL and local file if archived; (4) link rows to seed using a `registry_id` column (or a stable documented ID convention). Current versions schema lacks `registry_id`, so recommend adding it and backfilling only unambiguous mappings; if no unambiguous seed exists, flag for human resolution rather than guessing. (5) When a seed changes, update registry entry and preserve the old source/version rows; changing a portal URL does not itself create a new legal edition. (6) Record maintenance / unavailable capture under download-failed only when an identified instrument was attempted; use not-found only for investigated absence/misidentification, with dated rationale and recheck trigger.

## Exact ledger recommendation

No status or row edits are justified from this review alone. Retain all six rows as `not-found` with their individual findings. Recommended future schema addition: `registry_id` on versions.csv, populated only after explicit row-to-seed matching; optional `reviewed_at` and `recheck_condition` fields (or detailed dated notes) for investigation records. Do not make registry.csv the sole authority for versions or overwrite historical versions when updating seed metadata.

## Human decisions

Decide whether “not-found” means only no asserted standalone instrument, or also no identified candidate document. Prefer explicit subcategories (`not_found_standalone`, `misidentified`, `under_development`) if downstream users need machine interpretation. Decide whether to migrate registry linkage as a new CSV column or maintain a separate mapping table. The six conclusions should be periodically revisited when trigger conditions occur, not on a fabricated fixed interval.

# Official ESG regulation and guidance corpus

This directory stores a **curated seed corpus** of primary-source ESG regulations, standards, and official guidance. It is not yet exhaustive: every country and sub-national jurisdiction needs a dedicated collection pass.

## Provenance rules

- Prefer the issuing regulator, ministry, official gazette, stock exchange, or standard-setter.
- Keep the original URL and retrieval date in [`registry.csv`](registry.csv).
- Do not silently overwrite superseded editions; add a new record and preserve the old file.
- Before Lean formalization, record jurisdiction, legal status, effective date, language, version, and copyright/license constraints.
- A local file is a convenience mirror; the official URL remains authoritative.

## Current local files

- Global: GRI 305 (Chinese translation), 2016.
- European Union: URL registry entry for ESRS Delegated Regulation; EUR-Lex blocks automated mirroring in this environment.
- United States: URL registry entry for SEC climate disclosure final rule; SEC blocks automated mirroring in this environment.
- Hong Kong: expanded local collection in `asia-pacific/Hong_Kong/` with HKEX climate rules guidance/conclusions, current consolidated FAQs (EN/TC), HKFRS/ISSB mapping guidance, FSTB roadmap and 2026 Hong Kong building GHG accounting guidance.
- India: SEBI BRSR Core FAQ, 2021 BRSR format and memorandum, 2023 BRSR Core circular, and 2024 expert committee recommendations.
- Global: GRI 305 (Chinese translation), GHG Protocol Corporate Standard, and GRI 1 Foundation 2021.- China: Ministry of Finance application guide for the basic sustainability disclosure standard.
- Singapore: MAS sustainability disclosure page.
- Brazil: CVM Resolution 244/2026 URL registry entry; local mirroring may be added after access permits.
- Japan: Ministry of the Environment green-finance guideline URL registry entry; local mirroring may be added after access permits.

See `registry.csv` for additional official sources covering the UK, Australia, Canada, California, and South Africa.

## Scope warning

“ESG regulation” is not one globally uniform legal category. The corpus therefore distinguishes mandatory rules, comply-or-explain listing rules, voluntary standards, supervisory guidance, and official translations. Applicability must be checked against the relevant entity, listing status, size threshold, reporting period, and jurisdiction.

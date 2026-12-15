# Country/jurisdiction coverage audit — 2026-12-15

## Conclusion

**The archive does not cover every country/jurisdiction that should be tracked, and it cannot be described as a complete global country collection.** Its 219 ledger entries are mostly documents/editions, not 219 jurisdictions. An authoritative, globally exhaustive inventory of every national ESG guideline is not established in the repository.

For a reproducible minimum coverage test, this audit cross-checks `versions.csv` against the IFRS Foundation's jurisdictional progress list (the September 2026 adoption presentation indexed by IFRS) — 45 jurisdictions that have adopted, are introducing, or are considering ISSB-aligned sustainability disclosure requirements. This is a **high-priority sample**, not the complete universe of national ESG rules. The IFRS Foundation reported 36 such jurisdictions in June 2025 and later published further profiles/updates; see the official [2025 jurisdiction-profile announcement](https://www.ifrs.org/news-and-events/news/2025/06/ifrs-foundation-publishes-jurisdictional-profiles-issb-standards/) and the [September 2026 adoption presentation](https://www.ifrs.org/content/dam/ifrs/events-and-conferences/2026/september/wss-conference/plenary-session-adoption-of-ifrs-sustainability-disclosure-standards.pdf).

## Method and status definitions

Crosswalked the 45 jurisdictions listed in the September 2026 IFRS progress presentation against `official_sources/versions.csv`, `registry.csv`, and local files referenced in `local_file`.

- **Local file — partial**: at least one on-disk item related to the jurisdiction exists. This is not a claim that all current rules, historical editions, languages, amendments, or implementation guidance are present.
- **Official link only**: one or more entries point to an official regulator/standard-setter portal, but no corresponding local source document is mirrored. In several cases the link is a generic homepage, not the exact operative guideline.
- **No ledger row**: this high-priority reference jurisdiction has no clearly corresponding country-specific record in the current ledger. This does **not** prove that it has no ESG framework.

## 45-jurisdiction crosswalk

| Jurisdiction | Current archive evidence | Coverage assessment |
|---|---|---|
| Australia | `AU-ASIC-SR`, `AU_ASX_CG`; generic ASIC/ASX portals, no Australian disclosure standard mirrored | Official links only; not complete |
| Bangladesh | `BD_BSEC_ESG`; BSEC portal, not the Bangladesh Bank sustainability/climate disclosure guideline identified in regional progress | Official link exists, but wrong/inadequate issuer coverage; collect exact central-bank rule |
| European Union | NFRD, CSRD, ESRS, EU Taxonomy/SFDR items; EUR-Lex HTML/PDF copies | Local framework texts exist; national transposition, amendments and country application not mapped |
| Hong Kong SAR | HKEX Appendix C2 snapshots/current page, climate guidance, roadmap and HKFRS-related materials | Substantive local source set exists; still not a full edition-by-edition archive |
| Malaysia | `MY_Bursa_ESG` / `MY-Bursa-ESG`; Bursa portal only | Official link only |
| Mexico | `MX_ESG`; CNBV portal only | Official link only |
| Pakistan | `PK_SECP_ESG`; SECP portal only | Official link only; exact adoption rules/editions not identified |
| Singapore | MAS/SGX links (`SG_MAS`, `SG_SGX_Rule_711`, `SG-MAS-SGX`); no operative full text mirrored in the country collection | Official links only |
| Sri Lanka | `LK_CSE_ESG`; CSE portal only | Official link only |
| Tanzania | No country-specific ledger row | **Missing** |
| Türkiye | `Turkey-ESG`; KGK standards portal only | Official link only |
| Zambia | No country-specific ledger row | **Missing** |
| Brazil | CVM 193 link; local CVM 244 announcement HTML (not the resolution text) | Partial local artifact; operative regulation/amendments need full-text capture |
| Jordan | No country-specific ledger row | **Missing** |
| Philippines | `PH_SEC_ESG`; SEC portal only | Official link only |
| Qatar | `QA-QSE-ESG`; QSE portal only | Official link only |
| Chinese Taipei | No country-specific ledger row | **Missing** |
| Chile | `CL_CMF_461`; CMF portal/link only | Official link only |
| Ghana | `GH-GSE-ESG`; GSE portal only | Official link only |
| Indonesia | OJK POJK 51/2017 PDF, retrieved from Indonesia's national legal database mirror | Local legal text exists; verify against OJK original and add later standards/editions |
| Kazakhstan | No country-specific ledger row | **Missing** |
| Japan | MOE green-bond guidance PDFs (2022/2024 valid; 2020 file is truncated and fails `pdfinfo`); TSE/SSBJ references are portal-only | Local ESG-adjacent guidance exists, but Japanese SSBJ disclosure standards and mandatory scope are not mirrored; re-fetch 2020 PDF |
| Kenya | NSE ESG disclosures guidance (2021) PDF | Local source exists; later/current rules and earlier versions need confirmation |
| Rwanda | No country-specific ledger row | **Missing** |
| South Korea | K-ESG/KRX/K-Taxonomy portals (`Korea_KESG`, `Korea_KRX_ESG`, `Korea_Ktaxonomy`) | Official links only; no standards or historic editions mirrored |
| Thailand | `TH_SET_ESG`; SET portal only | Official link only |
| Honduras | No country-specific ledger row | **Missing** |
| Mongolia | No country-specific ledger row | **Missing** |
| New Zealand | `NZ_XRB_climate`; XRB climate-disclosure portal only | Official link only; NZ CS standards/amendments not mirrored |
| Oman | `OM-MS-ESG`; MSX portal only | Official link only |
| Panama | No country-specific ledger row | **Missing** |
| Peru | `PE_ESG`; SMV portal only | Official link only |
| Uganda | No country-specific ledger row | **Missing** |
| Zimbabwe | No country-specific ledger row | **Missing** |
| Bolivia | No country-specific ledger row | **Missing** |
| Canada | CSA/Canadian sustainability links and OSFI B-15 English/French PDFs | Local supervisory climate guideline exists, but not the general Canadian Sustainability Disclosure Standards texts or full adoption record |
| China | Ministry of Finance application guide HTML and generic MOF/exchange/taxonomy entries | Local application-guide artifact exists; national basic/sectoral standards and exchange rules/history are not fully mirrored |
| Costa Rica | No country-specific ledger row | **Missing** |
| El Salvador | No country-specific ledger row | **Missing** |
| Ethiopia | No country-specific ledger row | **Missing** |
| Kyrgyzstan | No country-specific ledger row | **Missing** |
| Nepal | No country-specific ledger row | **Missing** |
| Switzerland | SECO/SIX/taxonomy portals only | Official links only |
| United Kingdom | FCA SDR and UK SRS pages; taxonomy status recorded as not adopted | Official links only; no operative SRS or SDR source editions mirrored |
| Uzbekistan | No country-specific ledger row | **Missing** |

### Tally for the 45-jurisdiction reference set

- At least one related local artifact: **8** (EU, Hong Kong, Brazil, Indonesia, Japan, Kenya, Canada, China). Several are partial, adjacent, or only announcement/supervisory material.
- Official links but no adequate source set: **19**.
- No corresponding country-specific ledger row: **18**.
- Therefore **37/45** do not currently have a locally mirrored, demonstrably adequate national disclosure source set; even the 8 local-artifact cases have explicit scope/version gaps above.

## Wider country coverage is also incomplete

The 45-jurisdiction reference set is not all sovereign states and is not an exhaustive register of ESG policies. The current regional ledger itself shows further scope limitations:

- **Asia-Pacific:** many jurisdictions appear only as bare regulator/exchange homepages (e.g. Korea, Malaysia, Thailand, Philippines, Vietnam, Bangladesh, Pakistan, Sri Lanka). Numerous countries are not screened/documented at all, including Nepal, Bhutan, Maldives, Mongolia, Myanmar, Cambodia, Laos, Brunei, Timor-Leste, Papua New Guinea, Fiji and other Pacific island states.
- **Europe:** EU-level rules are collected, but the EU's member-state transposition/application layer is not inventoried country by country. Many European states have no own row (including Austria, Greece, Luxembourg, Czechia, Slovakia, Hungary, Romania, Bulgaria, Croatia, Slovenia, Estonia, Latvia, Lithuania, Cyprus and Malta). “No standalone ESG framework” is not equivalent to “no applicable rule”, because EU law applies.
- **Americas:** Brazil, Mexico, Chile, Colombia, Argentina, Peru and Uruguay mostly have live links, not local source corpora. Central America/Caribbean and several South American countries (e.g. Costa Rica, Panama, Bolivia, Ecuador, Paraguay, Venezuela, Guyana, Suriname, Jamaica, Trinidad and Tobago, Barbados, Bahamas, Dominican Republic and Haiti) are not systematically screened.
- **Africa/Middle East:** local files exist for South Africa, Nigeria, Kenya, Mauritius and the UAE. Ghana, Egypt, Morocco, Tunisia, Senegal, Côte d’Ivoire, Saudi Arabia, Qatar, Bahrain, Kuwait, Oman and Israel are mostly portal-only. Many countries are absent/not screened, including Tanzania, Zambia, Rwanda, Uganda, Zimbabwe, Botswana, Namibia, Ethiopia, Algeria, Jordan, Lebanon, Iraq and Iran.

These examples are **coverage gaps, not findings that those jurisdictions have no rules**. Each requires a targeted search of the relevant securities regulator, stock exchange, finance ministry and official gazette before assigning `not-found`.

## Prioritized next collection wave

1. **P0 — 18 completely missing ISSB-progress jurisdictions:** Bolivia, Chinese Taipei, Costa Rica, El Salvador, Ethiopia, Honduras, Jordan, Kazakhstan, Kyrgyzstan, Mongolia, Nepal, Panama, Rwanda, Tanzania, Uganda, Uzbekistan, Zambia and Zimbabwe. For each, identify regulator/official gazette, current standard, effective date, superseded editions and official URL; download source texts where permitted. Also re-collect Japan's 2020 MOE guideline: the only archived response was a truncated 5 MiB object without a PDF trailer/xref.
2. **P1 — replace generic portal rows with exact instruments:** Korea, Malaysia, Mexico, Pakistan, Singapore, Sri Lanka, Türkiye, Philippines, Qatar, Chile, Ghana, Thailand, New Zealand, Oman, Peru, Switzerland, UK, Australia and Bangladesh.
3. **P1 — complete partial local artifacts:** Canadian Sustainability Disclosure Standards (CSDS 1/2 and adoption status); Brazil CVM Resolution 193 and 244 operative texts; Chinese national basic/sectoral standards and exchange guidelines; Japan SSBJ standards/roadmap; Indonesia's subsequent sustainable-finance disclosures; current Kenyan and Hong Kong rule histories.
4. **P2 — create an ISO/UN M49 jurisdiction-by-jurisdiction register** for all sovereign states and separately labelled territories, recording one of: relevant official guideline found; regional/supranational rule applies; formal search found no instrument (with evidence); or not yet screened. Do not infer “no framework” from a missing ledger row.
5. **P2 — EU member-state supplement:** list CSRD/ESRS transposition laws, competent authorities, phased applicability, national options and amendment/correction notices for all 27 Member States; the union regulation alone does not establish country-by-country legal completeness.

## Bottom line

The repository is a useful **best-effort source seed and partial archive**, not a complete global ESG-guidelines collection. The absence of source rows for 18 of 45 high-priority ISSB jurisdictions, the 19 portal-only jurisdictions, broad regional screening gaps, and incomplete national transposition/history records mean the answer to “have we collected the corresponding materials for all countries that should be included?” is **no**. Use the prioritized missing list above as the next collection backlog.

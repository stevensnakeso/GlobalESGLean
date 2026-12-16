# Lean conversion report: Africa, Middle East, Brazil, Russia

| source path | sha256 (short) | module path | what was formalized | notes/skips |
|---|---|---|---|---|
| official_sources/africa/KE/NSE_ESG_Disclosures_Guidance_2021_en.pdf | 4301feb5ec89 | GlobalESGLean/Sources/Africa/KenyaNSE.lean | Scope emissions, energy/renewables bound, governance and stakeholder attestations | Illustrative arithmetic only; qualitative GRI alignment skipped |
| official_sources/africa/MU/Guideline_Corporate_and_Green_Bonds_2021_en.pdf | b10d4a7cce82 | GlobalESGLean/Sources/Africa/MauritiusBonds.lean | Bond principal/proceeds bound; green eligibility requires project, external review, annual report | Legal issuance procedures simplified |
| official_sources/africa/NG/NG_NSE_Sustainability_Disclosure_Guidelines_2018_en.pdf | 360cb5fbb0cc | GlobalESGLean/Sources/Africa/NigeriaNSE.lean | Scope emissions, employee/safety fields, anti-corruption and materiality attestations | Qualitative guideline text not exhaustively modeled |
| official_sources/africa/ZA/South_Africa_Green_Finance_Taxonomy_TrainTrainer_2022_en.pdf | ac65771db0b9 | GlobalESGLean/Sources/Africa/SAGreenTaxonomy.lean | Environmental objectives, taxonomy alignment, DNSH, minimum safeguards | Technical screening thresholds omitted |
| official_sources/africa/ZA/ZA-JSE-SDG-2022.pdf | dac92bbefb10 | GlobalESGLean/Sources/Africa/JSE.lean | Voluntary ESG pillars and optional SDG mapping | Draft guidance; no mandatory compliance claim |
| official_sources/middle-east/AE/ADX_ESG_Disclosure_Guidance_2025_en.pdf | 689db635c0a5 | GlobalESGLean/Sources/MiddleEast/ADX.lean | Scope emissions, energy/renewables bound, board and climate-risk process; MOCCAE monitoring/reporting obligation at the 500,000 mtCO2e annual Scope 1+2 threshold (UAE Cabinet Resolution 2024) | Illustrative checks only |
| official_sources/middle-east/AE/DFM_ESG_Reporting_Guide_2025_en.pdf | 3a0aa8cb2198 | GlobalESGLean/Sources/MiddleEast/DFM.lean | Scope 1+2 computation, water/waste fields, materiality and stakeholder process | No exhaustive KPI catalog |
| official_sources/latin-america/BR/CVM_Resolution_244_2026.html | 26ae0e172d | GlobalESGLean/Sources/LatinAmerica/BR_CVM244.lean | Metadata summary: voluntary adoption, CBPS/ISSB conformity, 3-year minimum, interruption notice | News/metadata capture; not full legal text |
| official_sources/europe/RU/Bank_of_Russia_Sustainability_XBRL_Taxonomy_v7.5.1.0.html | 88063f0955d2 | GlobalESGLean/Sources/Europe/RussiaBoXBRL.lean | Taxonomy version and issuer/listing metadata | Head-only capture; no XBRL concept validation |

All examples are illustrative and not issuer data.

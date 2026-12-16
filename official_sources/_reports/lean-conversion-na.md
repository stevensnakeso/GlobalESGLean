# North America Lean conversions

| source path | sha256 short | module path | formalized content | notes |
|---|---|---|---|---|
| `official_sources/north-america/CA/Federal/OSFI_B15_Climate_Risk_Management_2023_en.pdf` | `d608b05b8002` | `GlobalESGLean/Sources/Canada/OSFIB15.lean` | Governance accountability, transition plan, risk framework, data/tools, monitoring, scenario analysis | Bounded attestation model; qualitative effectiveness is not machine-verified. |
| `official_sources/north-america/CA/Federal/OSFI_B15_Gestion_des_risques_climatiques_2023_fr.pdf` | `e2c6f2fa0f18` | `GlobalESGLean/Sources/Canada/OSFIB15French.lean` | Translation correspondence marker | No separate full formalization; represented by English B-15 module. |
| `official_sources/north-america/US/Federal/US_SEC_Human_Capital_2020.pdf` | `bb5fc248f8c9` | `GlobalESGLean/Sources/US/SECHumanCapital.lean` | Item 101(c)(1)(xiii) human-capital resources, management measures/objectives, and non-exclusive attraction/development/retention examples | Principles-based, materiality-qualified topic inventory; no universal metrics. |
| `official_sources/north-america/US/Federal/US_SEC_Cybersecurity_2023.pdf` | `fd7cdab73704` | `GlobalESGLean/Sources/US/SECCybersecurity.lean` | Form 8-K Item 1.05(a)-(b) incident nature/scope/timing/impact and amendment; Reg S-K Item 106(b)-(c) risk processes, strategy effects, board oversight, management role; Form 20-F Item 16K governance | Inventory is descriptive and not a compliance engine; four-business-day timing and Attorney General delay remain modeled separately. |
| `official_sources/north-america/US/Federal/US_SEC_Climate_Rule_2024.pdf` | `27cd8b8a09e9` | `GlobalESGLean/Sources/US/SECClimate.lean` | Complete Subpart 1500 Items 1500-1508 (definitions, governance, strategy, risk management, targets, GHG metrics, attestation, safe harbor, Inline XBRL) plus Form 10-K/10-Q/20-F filing structure | Applicability strings summarize adopted conditions; not a compliance engine and exact phase-in dates remain outside scope. |

All models are illustrative, bounded representations and do not constitute legal advice or a complete compliance test.

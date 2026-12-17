# Lean conversion manifest — official_sources → GlobalESGLean modules

Generated: 2026-12-15 (consolidated from the eight per-batch reports in this directory).
Verification: `cd /home/user/GlobalESGLean && PATH="$HOME/.elan/bin:$PATH" lake build GlobalESGLean`
→ exit 0, 72/72 modules (66 new conversion modules + 4 pre-existing modules), Lean 4.19.0 / Lake 5.0.0.

## Coverage summary

| batch | source files | modules | report |
|---|---|---|---|
| Africa / Middle-East / Brazil / Russia | 9 | 9 | `lean-conversion-africa-me-br-ru.md` |
| Asia-Pacific: India, Indonesia, Japan, Singapore, China | 12 (14 incl. HTML twins) | 12 | `lean-conversion-in-apac.md` |
| Asia-Pacific: Hong Kong (incl. history + zh mirrors) | 16 | 11 | `lean-conversion-hk.md` |
| Europe: EU instruments + UN M49 | 11 | 12 | `lean-conversion-eu.md` |
| Global: GHG Protocol, GRI, PCAF | 10 | 9 | `lean-conversion-ghg-gri-pcaf.md` |
| Global: SBTi, TNFD, TCFD recommendations | 5 | 5 | `lean-conversion-sbti-tnfd.md` |
| Global: TCFD status reports | 3 | 3 (+1 shared series module) | `lean-conversion-tcfd-status.md` |
| North America: Canada OSFI, US SEC | 5 | 5 | `lean-conversion-na.md` |
| **Total** | **71 distinct documents** (74 files incl. duplicates/stubs) | **66 new modules** | — |

All 74 mirrored PDF/HTML files are accounted for: every file is either formalized
(mapped to a module), recorded as a translation duplicate referencing its English
module, or recorded as a metadata-only/stub capture with the reason.

## Current index (inventory snapshot 2026-12-17)

The 2026-12-15 snapshot above is retained as historical evidence and should not be read as the current inventory. Current repository inventory: 83 raw PDF/HTML files (excluding top-level underscore auxiliary directories), 78 Lean files. Deduplicated-version count, provision count, implemented-check count, and human-verification totals are not centrally tallied; no full-coverage claim follows from artifact counts. Use the README's statistics table for current status; this manifest remains a source-to-module index plus dated batch reports.


1. **Versioning over rewriting**: amendments, historical editions and consultation
   documents are separate versioned modules (e.g. ESRS amendment vs consolidated text,
   SBTi v1.1 vs v1.3.2, TCFD status report series, HK historical snapshots).
2. **Translation duplicates** (zh/ja/fr mirrors of an English edition) do not get
   separate normative modules; they are cross-referenced in the English module's
   docstring and listed in the batch reports.
3. **Head-only captures**: the EUR-Lex HTML mirrors (CSRD, ESRS, Taxonomy, SFDR,
   NFRD, etc.) contain no article text; live retrieval returned HTTP 202 empty
   bodies. They are preserved as clearly-labelled metadata-only modules with no
   normative claims. The two substantive ESRS PDFs were formalized instead.
4. **Stub sources**: SEBI BRSR Core Industry Standards 2024 PDF (~312 words, a
   pointer document) and the MAS Singapore maintenance-page snapshot are formalized
   as bounded stubs with honest docstrings.
5. **Bounded models**: all formalizations are selective, bounded-integer models of
   normative content with provenance docstrings (source path, SHA-256 short, issuer,
   version) and illustrative samples checked by `decide`; they are not exhaustive
   reproductions or legal opinions.

## Module tree (66 new modules)

```text
GlobalESGLean/
├── Sources/
│   ├── Africa/        JSE, KenyaNSE, MauritiusBonds, NigeriaNSE, SAGreenTaxonomy
│   ├── Canada/        OSFIB15, OSFIB15French (translation marker)
│   ├── China/         DisclosureGuide
│   ├── EU/            CSRD, ESRS, ESRSAmendment2025, ESRSConsolidated2025,
│   │                  ESRSHTML, ClimateDelegatedHTML, ComplementaryDelegatedHTML,
│   │                  NFRDHTML, SFDRHTML, TaxonomyHTML, TaxonomyDisclosureHTML
│   ├── Europe/        RussiaBoXBRL
│   ├── HK/            AppendixC2, AppendixC2History2024, BuildingGHG2026,
│   │                  ClimateConsultation2024, ClimateFAQ2026, ClimateGuidance2024,
│   │                  ESGReview2015, ESGReview2019, HKFRSSDS2024, ISSBGuide2025,
│   │                  Roadmap2024
│   ├── India/         BRSR2021, BRSRCore2023, BRSRCoreFAQ2023,
│   │                  BRSRCoreIndustryStandards2024, BRSRMemorandum2021,
│   │                  BRSRRecommendations2024
│   ├── Indonesia/     OJK51
│   ├── Japan/         MOEGF2022, MOEGF2024
│   ├── LatinAmerica/  BR_CVM244
│   ├── MiddleEast/    ADX, DFM
│   ├── Singapore/     MASSustainabilityDisclosures
│   ├── UN/            M49
│   └── US/            SECClimate, SECCybersecurity, SECHumanCapital
└── Standards/
    ├── GHGProtocol/   Corporate, Scope2, Scope3, Scope2RevisionGuide2024
    ├── GRI/           Foundation, ClimateChange2025, JustTransition2025Proposal,
    │                  Emissions2016
    ├── PCAF/          PartA
    ├── SBTi/          NetZeroV1_1, NetZeroV1_3_2
    ├── TCFD/          Recommendations2017, StatusReportSeries,
    │                  StatusReport2021, StatusReport2022, StatusReport2023
    └── TNFD/          Recommendations, LEAP
```
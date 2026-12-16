import GlobalESGLean.Standards.TCFD.StatusReportSeries

namespace GlobalESGLean.Standards.TCFD

/-!
# TCFD 2022 Status Report (fifth annual)

Provenance: `official_sources/global/TCFD/history/TCFD_Status_Report_2022.pdf`
SHA-256 (first 12): `eb8d6c9fbd62`. Selective headline monitoring facts only;
source counts carry qualifiers and are not independently validated.
-/

def statusReport2022 : StatusReport :=
  { reportYear := 2022
    reportTitle := "TCFD 2022 Status Report (fifth annual)"
    supportEndorsements := { label := "TCFD supporters", countApprox := 3960, unit := "supporters (source total)" }
    jurisdictionFacts :=
      [ { jurisdiction := "United States", fact := "SEC proposed climate disclosure rule among 2022 public-sector actions; proposed, not final requirement" }
      , { jurisdiction := "Global", fact := "Jurisdictions and standard-setters drew on TCFD recommendations in developing reporting requirements and standards" } ]
    monitoringFacts :=
      [ { label := "TCFD supporters", value := 3960, unit := "supporters", sourceNote := "Figure D1 discussion; approximately 3,960 total, including 3,723 companies and 237 other organizations" }
      , { label := "Companies supporting TCFD", value := 3723, unit := "companies", sourceNote := "Figure D1 discussion; subpopulation of supporters" }
      , { label := "Other TCFD supporters", value := 237, unit := "organizations", sourceNote := "Figure D1 discussion; e.g. industry associations and governments" }
      , { label := "Financial-institution supporters calling for disclosure", value := 680, unit := "financial institutions (more than)", sourceNote := "CDP figure cited in report; call addressed to nearly 10,400 companies" }
      , { label := "Assets represented in CDP call", value := 130, unit := "US$ trillion (more than)", sourceNote := "CDP figure cited; financial institutions' reported assets" }
      , { label := "Companies in TCFD review population", value := 1651, unit := "companies", sourceNote := "Review population; report discussion of challenges in TCFD-aligned reporting" }
      , { label := "Companies identifying reporting challenges", value := 226, unit := "companies", sourceNote := "Among the review population; challenge responses, not aligned-reporting count" } ]
    sourcePath := "official_sources/global/TCFD/history/TCFD_Status_Report_2022.pdf"
    sha256Short := "eb8d6c9fbd62" }

example : statusReport2022.reportYear = 2022 := by rfl
example : statusReport2022.monitoringFacts.length = 7 := by decide

/-- Source-reported increase in headline supporter count: 3,960 - 2,600.
    References the first monitoring fact of each report; literals mirror
    `statusReport2021.monitoringFacts[0]` and
    `statusReport2022.monitoringFacts[0]`. -/
example : countIncrease
    { label := "TCFD supporters (2021)", value := 2600, unit := "organizations (over)", sourceNote := "statusReport2021.monitoringFacts[0]" }
    { label := "TCFD supporters (2022)", value := 3960, unit := "supporters", sourceNote := "statusReport2022.monitoringFacts[0]" }
    = 1360 := by decide

end GlobalESGLean.Standards.TCFD

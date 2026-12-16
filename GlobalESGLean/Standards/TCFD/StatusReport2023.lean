import GlobalESGLean.Standards.TCFD.StatusReportSeries

namespace GlobalESGLean.Standards.TCFD

/-!
# FSB Progress Report on Climate-Related Disclosures 2023 (12 October 2023)

Provenance: `official_sources/global/TCFD/history/TCFD_Status_Report_2023.pdf`
SHA-256 (first 12): `8eba07919374`. Selected monitoring facts only, not a full
report transcription or normative assessment. Some counts concern surveyed
jurisdictions, others company samples; denominators are retained in notes.
-/

def statusReport2023 : StatusReport :=
  { reportYear := 2023
    reportTitle := "FSB Progress Report on Climate-Related Disclosures 2023"
    supportEndorsements := { label := "companies and organisations supporting TCFD", countApprox := 4800, unit := "approximately, worldwide" }
    jurisdictionFacts :=
      [ { jurisdiction := "FSB jurisdictions", fact := "All had requirements, guidance, expectations or steps such as proposals in respect of climate-related disclosures (survey progress report)" }
      , { jurisdiction := "Survey jurisdictions", fact := "17 of 24 said they had taken adoption/implementation actions, compared with 14 of 24 last year" }
      , { jurisdiction := "Jurisdictions with actions", fact := "20 jurisdictions had taken additional actions to set requirements or guidance, as described in report" } ]
    monitoringFacts :=
      [ { label := "TCFD supporters", value := 4800, unit := "companies and organisations (approximately)", sourceNote := "Progress report discussion, p. 7; worldwide" }
      , { label := "Jurisdictions reporting active adoption/implementation actions", value := 17, unit := "jurisdictions of 24 surveyed", sourceNote := "Jurisdiction progress section; prior-year comparator 14 of 24" }
      , { label := "Prior-year jurisdictions reporting actions", value := 14, unit := "jurisdictions of 24 surveyed", sourceNote := "Jurisdiction progress section; 2022 comparator as reported in 2023" }
      , { label := "Companies in corporate disclosure analysis", value := 20, unit := "companies", sourceNote := "Corporate reporting analysis, p. 9; companies' 2022 annual reports" }
      , { label := "Financial institutions in CDP disclosure call", value := 680, unit := "financial institutions (more than)", sourceNote := "CDP statistic referenced in report; over US$130tn assets (p. 7)" }
      , { label := "Assets represented in CDP call", value := 130, unit := "US$ trillion (more than)", sourceNote := "CDP figure cited; associated with 680+ financial institutions" } ]
    sourcePath := "official_sources/global/TCFD/history/TCFD_Status_Report_2023.pdf"
    sha256Short := "8eba07919374" }

example : statusReport2023.reportYear = 2023 := by rfl
example : statusReport2023.monitoringFacts.length = 6 := by decide
example : statusReport2023.monitoringFacts[1]!.value - statusReport2023.monitoringFacts[2]!.value = 3 := by decide

end GlobalESGLean.Standards.TCFD

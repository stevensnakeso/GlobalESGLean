import GlobalESGLean.Standards.TCFD.StatusReportSeries

namespace GlobalESGLean.Standards.TCFD

/-!
# TCFD Progress Report on Climate-Related Disclosures 2023 (12 October 2023)

Provenance: `official_sources/global/TCFD/history/TCFD_Status_Report_2023.pdf`
SHA-256 (first 12): `8eba07919374`. Issued under the Financial Stability Board
(FSB); the TCFD had folded into the IFRS Foundation by this point.
Jurisdiction: global. ESG dimensions: environmental (climate), governance.

Monitoring document: FSB progress report on climate-related disclosures,
covering jurisdictional actions and corporate reporting trends. Facts below are
as stated in the source; this is an interpretation, not a complete reproduction.
-/

def statusReport2023 : StatusReport :=
  { reportYear := 2023
    reportTitle := "FSB Progress Report on Climate-Related Disclosures 2023"
    supportEndorsements :=
      { label := "companies and organisations supporting the TCFD recommendations"
        countApprox := 4800
        unit := "companies and organisations worldwide" }
    jurisdictionFacts :=
      [ { jurisdiction := "jurisdictional actions"
          fact := "20 jurisdictions had taken additional actions to set requirements or guidance; 17 of 24 jurisdictions reported actions (prior year: 14 of 24)" }
      , { jurisdiction := "mandatory approaches"
          fact := "39 adopt a mandatory approach while 8 jurisdictions classify approaches differently (as reported in the source)" }
      , { jurisdiction := "corporate reporting"
          fact := "Analysis based on 20 companies' 2022 annual reports among the reviewed population" } ]
    sourcePath := "official_sources/global/TCFD/history/TCFD_Status_Report_2023.pdf"
    sha256Short := "8eba07919374" }

example : statusReport2023.reportYear = 2023 := by rfl
example : statusReport2023.supportEndorsements.countApprox = 4800 := by rfl

end GlobalESGLean.Standards.TCFD
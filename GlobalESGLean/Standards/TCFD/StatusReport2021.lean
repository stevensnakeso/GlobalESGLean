import GlobalESGLean.Standards.TCFD.StatusReportSeries

namespace GlobalESGLean.Standards.TCFD

/-!
# TCFD 2021 Status Report (fourth annual, October 2021)

Provenance: `official_sources/global/TCFD/history/TCFD_Status_Report_2021.pdf`
SHA-256 (first 12): `431ba4b72b10`. Issuer: TCFD, addressed to the FSB Chair.
Jurisdiction: global. ESG dimensions: environmental (climate), governance.

Monitoring document: records progress since the September 2020 report. Facts
below are as stated in the source; this is an interpretation, not a complete
reproduction.
-/

def statusReport2021 : StatusReport :=
  { reportYear := 2021
    reportTitle := "TCFD 2021 Status Report (fourth annual)"
    supportEndorsements :=
      { label := "organizations endorsing the TCFD recommendations"
        countApprox := 2600
        unit := "organizations (increase of over 70% since the prior year)" }
    jurisdictionFacts :=
      [ { jurisdiction := "global"
          fact := "12 governments and dozens of central banks referenced as engaged" }
      , { jurisdiction := "corporate reporting"
          fact := "Review of more than 1,600 companies found the greatest-ever growth in disclosures aligned with the TCFD recommendations; approximately 200 organizations reported TCFD-aligned disclosures" }
      , { jurisdiction := "Japan"
          fact := "Japan TCFD Consortium comprised 350 companies and produced three TCFD-specific implementation guides (as of July 2021)" } ]
    sourcePath := "official_sources/global/TCFD/history/TCFD_Status_Report_2021.pdf"
    sha256Short := "431ba4b72b10" }

example : statusReport2021.reportYear = 2021 := by rfl
example : statusReport2021.supportEndorsements.countApprox = 2600 := by rfl

end GlobalESGLean.Standards.TCFD
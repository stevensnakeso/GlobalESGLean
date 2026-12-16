import GlobalESGLean.Standards.TCFD.StatusReportSeries

namespace GlobalESGLean.Standards.TCFD

/-!
# TCFD 2022 Status Report (fifth annual, 2022)

Provenance: `official_sources/global/TCFD/history/TCFD_Status_Report_2022.pdf`
SHA-256 (first 12): `eb8d6c9fbd62`. Issuer: TCFD, addressed to the FSB Chair.
Jurisdiction: global. ESG dimensions: environmental (climate), governance.

Monitoring document: records milestones since the 2017 release of the
recommendations and developments since the October 2021 report. Facts below are
as stated in the source; this is an interpretation, not a complete reproduction.
-/

def statusReport2022 : StatusReport :=
  { reportYear := 2022
    reportTitle := "TCFD 2022 Status Report (fifth annual)"
    supportEndorsements :=
      { label := "financial institutions calling for corporate environmental data disclosure (CDP figure cited)"
        countApprox := 680
        unit := "financial institutions with US$130+ trillion in assets, calling on nearly 10,400 companies" }
    jurisdictionFacts :=
      { jurisdiction := "corporate reporting"
        fact := "Review population of 1,651 companies; 226 companies identified several challenges in TCFD-aligned reporting" } ::
      [ { jurisdiction := "global"
          fact := "Nearly 200 governments referenced in the Paris Agreement context; close to 8,000 companies referenced via CDP data calls" } ]
    sourcePath := "official_sources/global/TCFD/history/TCFD_Status_Report_2022.pdf"
    sha256Short := "eb8d6c9fbd62" }

example : statusReport2022.reportYear = 2022 := by rfl
example : statusReport2022.jurisdictionFacts.length = 2 := by rfl

end GlobalESGLean.Standards.TCFD
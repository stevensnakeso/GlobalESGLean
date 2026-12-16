import GlobalESGLean.Standards.TCFD.StatusReportSeries

namespace GlobalESGLean.Standards.TCFD

/-!
# TCFD 2021 Status Report (fourth annual, October 2021)

Provenance: `official_sources/global/TCFD/history/TCFD_Status_Report_2021.pdf`
SHA-256 (first 12): `431ba4b72b10`. Headline, selective monitoring extraction;
figures are source-reported, not independently validated and not normative.
Source locations below refer to printed pages/sections where available.
-/

def statusReport2021 : StatusReport :=
  { reportYear := 2021
    reportTitle := "TCFD 2021 Status Report (fourth annual)"
    supportEndorsements := { label := "TCFD supporters", countApprox := 2600, unit := "organizations (over)" }
    jurisdictionFacts :=
      [ { jurisdiction := "Brazil", fact := "Central bank announced mandatory TCFD-aligned requirements (jurisdiction developments section, p. 13)" }
      , { jurisdiction := "Japan", fact := "Revised Corporate Governance Code required certain listed companies to enhance TCFD-based disclosure from June 2021 (jurisdiction developments section)" }
      , { jurisdiction := "Singapore", fact := "Exchange proposed comply-or-explain roadmap from 2022, with mandatory phases described for 2023–24 (jurisdiction developments section)" }
      , { jurisdiction := "New Zealand", fact := "Bill proposed mandatory climate disclosures for approximately 200 organizations (jurisdiction developments section)" } ]
    monitoringFacts :=
      [ { label := "TCFD supporters", value := 2600, unit := "organizations (over)", sourceNote := "Executive summary / initiatives supporting TCFD; as of 6 Oct 2021" }
      , { label := "Financial-institution supporters", value := 1069, unit := "financial institutions", sourceNote := "Initiatives supporting TCFD, p. 4; included within 2,600+ supporters" }
      , { label := "Assets represented by financial-institution supporters", value := 194, unit := "US$ trillion", sourceNote := "Initiatives supporting TCFD, p. 4; source says $194 trillion" }
      , { label := "Companies reviewed", value := 1600, unit := "companies (more than)", sourceNote := "Executive summary; review population qualifier is more than 1,600" }
      , { label := "Organizations reporting TCFD-aligned disclosures", value := 200, unit := "organizations (approximately)", sourceNote := "Reporting trends discussion; approximate count" }
      , { label := "Japan TCFD Consortium membership", value := 350, unit := "companies", sourceNote := "Japan consortium discussion; as of July 2021" }
      , { label := "Japan TCFD Consortium implementation guides", value := 3, unit := "guides", sourceNote := "Japan consortium discussion; TCFD-specific guides" } ]
    sourcePath := "official_sources/global/TCFD/history/TCFD_Status_Report_2021.pdf"
    sha256Short := "431ba4b72b10" }

example : statusReport2021.reportYear = 2021 := by rfl
example : statusReport2021.monitoringFacts.length = 7 := by decide

end GlobalESGLean.Standards.TCFD

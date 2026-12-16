import GlobalESGLean.Basic

namespace GlobalESGLean.Standards.TCFD

/-!
# TCFD Status Report series — shared structures

The TCFD published annual status reports documenting progress in the adoption
and implementation of its recommendations (monitoring documents, not new
normative instruments). This module defines the shared record structure used by
`StatusReport2021.lean`, `StatusReport2022.lean`, and `StatusReport2023.lean`.
-/

/-- A monitored supporter or adopter population mentioned in a status report. -/
structure SupporterPopulation where
  label : String
  countApprox : Nat
  unit : String
  deriving Repr

/-- A jurisdiction-level adoption fact reported in a status report. -/
structure JurisdictionFact where
  jurisdiction : String
  fact : String
  deriving Repr

/-- An annual TCFD status report as modeled here: headline monitoring facts. -/
structure StatusReport where
  reportYear : Nat
  reportTitle : String
  supportEndorsements : SupporterPopulation
  jurisdictionFacts : List JurisdictionFact
  sourcePath : String
  sha256Short : String
  deriving Repr

/-- Status reports form a versioned monitoring series; each year's report is
    preserved as a separate version rather than rewriting prior reports. -/
def seriesYears : List Nat := [2021, 2022, 2023]

end GlobalESGLean.Standards.TCFD
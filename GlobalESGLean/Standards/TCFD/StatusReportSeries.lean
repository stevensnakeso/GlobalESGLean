import GlobalESGLean.Basic

namespace GlobalESGLean.Standards.TCFD

/-!
# TCFD Status Report series — shared structures

Annual reports are monitoring documents, not normative instruments. The selected
facts below support comparable retrieval, not proof of qualitative conclusions.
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

/-- Comparable headline metric with its units and source locator/qualifier. -/
structure MonitoringFact where
  label : String
  value : Nat
  unit : String
  sourceNote : String
  deriving Repr

instance : Inhabited MonitoringFact :=
  ⟨{ label := "", value := 0, unit := "", sourceNote := "" }⟩

/-- An annual TCFD status report as modeled here: selected monitoring facts. -/
structure StatusReport where
  reportYear : Nat
  reportTitle : String
  supportEndorsements : SupporterPopulation
  jurisdictionFacts : List JurisdictionFact
  monitoringFacts : List MonitoringFact
  sourcePath : String
  sha256Short : String
  deriving Repr

/-- Status reports form a versioned monitoring series. -/
def seriesYears : List Nat := [2021, 2022, 2023]

/-- Arithmetic comparison of two comparable counts; conclusions remain bounded
    to the stated source figures and do not imply causal or qualitative change. -/
def countIncrease (earlier later : MonitoringFact) : Nat := later.value - earlier.value

end GlobalESGLean.Standards.TCFD

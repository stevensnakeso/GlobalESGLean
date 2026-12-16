import GlobalESGLean.Basic

/-!
# EU Taxonomy Climate Delegated Act amendment: bounded model

Commission Delegated Regulation (EU) 2023/2485 of 27 June 2023, OJ L,
2023/2485, 21.11.2023; CELEX 32023R2485. Authentic OJ text manually retrieved
2026-12-16 from `official_sources/europe/EU/OJ%3AL_202302485%3AEN%3ATXT.pdf`,
SHA-256 prefix `73edb17c2222`; the mirrored HTML file remains a head-only capture.

This is an amendment instrument, not a standalone screening regime: it amends
Annexes I and II to Commission Delegated Regulation (EU) 2021/2139. The model
records selected amendment areas: expanded/modified climate-mitigation criteria
including manufacturing and transport (notably electrical equipment, low-carbon
vehicle/rail components, aircraft and waterborne transport), transport-related
criteria, and climate-adaptation additions/changes including adaptation
consultancy/software and nature-based flood/drought protection. It also models
that amendments can address DNSH criteria. It does not enumerate every amended
section, reproduce thresholds, or decide activity alignment.
-/
namespace GlobalESGLean.Sources.EU.ComplementaryDelegatedHTML
/-- CELEX metadata. -/
def celex : String := "32023R2485"
/-- Assigned source path. -/
def sourcePath : String := "official_sources/europe/EU/Complementary-Delegated-2023-2485.html"
/-- Short checksum of the mirrored HTML. -/
def sourceSHA256Short : String := "c774ee465364"
/-- Operative text is modeled from the separately retrieved OJ PDF. -/
def normativeTextAvailable : Bool := true

/-- The legal instrument amended by this versioned amendment. -/
def amendsCELEX : String := "32021R2139"
inductive CriteriaArea where
  | manufacturing | roadRailTransport | airTransport | maritimeTransport
  | climateAdaptationServices | natureBasedSolutions | dnsHCriteria
  deriving DecidableEq, Repr

/-- A selected abstract record of an Annex I/II amendment. -/
structure ScreeningCriteriaAmendment where
  area : CriteriaArea
  amendsAnnexI : Bool
  amendsAnnexII : Bool
  effectiveFrom2024 : Bool
  deriving DecidableEq, Repr

/-- Article 1's scope: changes are to one or both Annexes of Regulation 2021/2139. -/
def validAmendment (a : ScreeningCriteriaAmendment) : Prop :=
  (a.amendsAnnexI = true ∨ a.amendsAnnexII = true) ∧ a.effectiveFrom2024 = true

def manufacturingChange : ScreeningCriteriaAmendment := ⟨.manufacturing, true, false, true⟩
def adaptationChange : ScreeningCriteriaAmendment := ⟨.climateAdaptationServices, false, true, true⟩
def transportChange : ScreeningCriteriaAmendment := ⟨.airTransport, true, false, true⟩
example : validAmendment manufacturingChange := by unfold validAmendment manufacturingChange; decide
example : validAmendment adaptationChange := by unfold validAmendment adaptationChange; decide
example : validAmendment transportChange := by unfold validAmendment transportChange; decide
example : amendsCELEX = "32021R2139" := by decide
end GlobalESGLean.Sources.EU.ComplementaryDelegatedHTML

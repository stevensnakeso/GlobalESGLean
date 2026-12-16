import GlobalESGLean.Basic
namespace GlobalESGLean.Sources.Africa.SAGreenTaxonomy
/-- South African Green Finance Taxonomy Train-the-Trainer (Sep 2022), Source: `official_sources/africa/ZA/South_Africa_Green_Finance_Taxonomy_TrainTrainer_2022_en.pdf` (SHA256 ac65771db0b9). -/
inductive Objective | climateMitigation | climateAdaptation | water | circularity | pollution | biodiversity deriving DecidableEq, Repr
structure Activity where
  substantialObjective : Objective
  taxonomyAligned : Bool
  doNoSignificantHarm : Bool
  minimumSafeguards : Bool
  deriving DecidableEq, Repr
/-- Taxonomy alignment requires DNSH and minimum safeguards in addition to an objective. -/
def aligned (a : Activity) : Bool := a.taxonomyAligned && a.doNoSignificantHarm && a.minimumSafeguards
/-- Illustrative activity. -/
def sample : Activity := {substantialObjective:=.climateMitigation,taxonomyAligned:=true,doNoSignificantHarm:=true,minimumSafeguards:=true}
theorem sample_aligned : aligned sample = true := by decide
end GlobalESGLean.Sources.Africa.SAGreenTaxonomy

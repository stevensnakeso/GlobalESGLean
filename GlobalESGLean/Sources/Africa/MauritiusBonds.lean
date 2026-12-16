import GlobalESGLean.Basic
namespace GlobalESGLean.Sources.Africa.MauritiusBonds
/-- Mauritius Guidelines for Issue of Corporate and Green Bonds (Sep 2021), Source: `official_sources/africa/MU/Guideline_Corporate_and_Green_Bonds_2021_en.pdf` (SHA256 b10d4a7cce82). -/
structure Bond where
  principal : Nat
  maturityYears : Nat
  proceedsGreen : Nat
  eligibleProject : Bool
  externalReview : Bool
  annualReporting : Bool
  deriving DecidableEq, Repr
/-- Green proceeds cannot exceed principal. -/
def proceedsBound (b : Bond) : Prop := b.proceedsGreen ≤ b.principal
/-- Green bond eligibility requires project, review and annual reporting. -/
def eligible (b : Bond) : Bool := b.eligibleProject && b.externalReview && b.annualReporting
/-- Illustrative bond. -/
def sample : Bond := {principal:=100, maturityYears:=5, proceedsGreen:=100, eligibleProject:=true, externalReview:=true, annualReporting:=true}
theorem sample_proceeds : proceedsBound sample := by unfold proceedsBound; decide
theorem sample_eligible : eligible sample = true := by decide
end GlobalESGLean.Sources.Africa.MauritiusBonds

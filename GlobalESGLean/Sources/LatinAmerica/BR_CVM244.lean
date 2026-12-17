import GlobalESGLean.Basic
namespace GlobalESGLean.Sources.LatinAmerica.BR_CVM244
/-- CVM Resolution 244 (29 May 2026) news capture, SHA256 26ae0e172d77. Source: `official_sources/latin-america/BR/CVM_Resolution_244_2026.html`. The HTML records policy metadata and summary; full resolution text is not embedded. -/
structure ResolutionMetadata where
  resolutionNumber : Nat
  publishedYear : Nat
  voluntaryAdoption : Bool
  cbpsIssbRequiredWhenReporting : Bool
  minimumConsecutiveExercises : Nat
  interruptionNoticeRequired : Bool
  deriving DecidableEq, Repr
/-- Metadata summary: voluntary adoption, CBPS/ISSB conformity, three-year minimum and prior notice. -/
def summary : ResolutionMetadata := {resolutionNumber:=244,publishedYear:=2026,voluntaryAdoption:=true,cbpsIssbRequiredWhenReporting:=true,minimumConsecutiveExercises:=3,interruptionNoticeRequired:=true}
/-- The captured page is not a substitute for legal-text interpretation. -/
def metadataOnly : Bool := true
theorem summary_three_year_minimum : summary.minimumConsecutiveExercises = 3 := by decide
theorem summary_is_metadata_only : metadataOnly = true := by decide
end GlobalESGLean.Sources.LatinAmerica.BR_CVM244

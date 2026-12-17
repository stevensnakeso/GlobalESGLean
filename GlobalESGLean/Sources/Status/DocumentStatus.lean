import GlobalESGLean.Basic

namespace GlobalESGLean.Sources.Status

/-- Text access and legal applicability are separate attestations. Filename is descriptive only and is never used for selection. -/
structure DocumentStatus where
  source : String
  textContentAvailable : Bool
  applicabilityStatus : String
  verifiedAt : String
  humanConfirmed : Bool
  deriving DecidableEq, Repr

/-- A status record is selectable only after an identified source, dated verification, and explicit human confirmation. -/
def verifiedForUse (s : DocumentStatus) : Prop :=
  s.source != "" ∧ s.verifiedAt != "" ∧ s.humanConfirmed = true ∧ s.textContentAvailable = true ∧ s.applicabilityStatus != ""

/-- Filename strings, including the word Current, cannot determine applicability. -/
def filenameMaySelect (_filename : String) : Bool := false
example : filenameMaySelect "Rule_Current.pdf" = false := by decide
end GlobalESGLean.Sources.Status

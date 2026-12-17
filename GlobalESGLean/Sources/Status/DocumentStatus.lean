import GlobalESGLean.Basic

namespace GlobalESGLean.Sources.Status

/-- Legal applicability is an explicit reviewed state, never inferred from a filename. -/
inductive ApplicabilityStatus where
  | applicable
  | notApplicable
  | suspended
  | superseded
  | pendingVerification
  deriving DecidableEq, Repr

/-- A source record keeps text access, human review, legal state, and date evidence separate.
Dates use bounded YYYYMMDD naturals; `intervalVerified` is false when an effective date is
not established by the source record. -/
structure DocumentStatus where
  source : String
  textContentAvailable : Bool
  humanConfirmed : Bool
  applicabilityStatus : ApplicabilityStatus
  verifiedAt : String
  notes : String := ""
  validFrom : Option Nat := none
  validTo : Option Nat := none
  intervalVerified : Bool := false
  deriving DecidableEq, Repr

/-- The interval is well formed when both supplied endpoints are bounded calendar dates
and the lower endpoint does not exceed the upper endpoint. -/
def validInterval (s : DocumentStatus) : Bool :=
  let bounded : Nat → Bool := fun d => decide (d ≥ 10101) && decide (d ≤ 99991231)
  (s.validFrom.map bounded |>.getD true) &&
    (s.validTo.map bounded |>.getD true) &&
    match s.validFrom, s.validTo with
    | some f, some t => decide (f ≤ t)
    | _, _ => true

/-- A reviewed, text-available applicable record is selectable only with verified interval evidence. -/
def verifiedForUse (s : DocumentStatus) : Prop :=
  s.source != "" ∧ s.verifiedAt != "" ∧ s.humanConfirmed = true ∧
    s.textContentAvailable = true ∧ s.applicabilityStatus = .applicable ∧
    s.intervalVerified = true ∧ validInterval s = true

/-- Select a status for an as-of date; boundaries are inclusive. -/
def statusAllowsSelection (s : DocumentStatus) (asOf : Nat) : Bool :=
  s.source != "" && s.verifiedAt != "" && s.humanConfirmed && s.textContentAvailable &&
    s.applicabilityStatus == .applicable && s.intervalVerified && validInterval s &&
    (s.validFrom.map (fun d => decide (d ≤ asOf)) |>.getD true) &&
    (s.validTo.map (fun d => decide (asOf ≤ d)) |>.getD true)

/-- Filename strings, including the word Current, cannot determine applicability. -/
def filenameMaySelect (_filename : String) : Bool := false
example : filenameMaySelect "Rule_Current.pdf" = false := by decide

/-- A human-reviewed but legally inapplicable record is excluded. -/
example : statusAllowsSelection
    { source := "x", textContentAvailable := true, humanConfirmed := true,
      applicabilityStatus := .notApplicable, verifiedAt := "2026-01-01",
      validFrom := some 20200101, validTo := none, intervalVerified := true } 20260101 = false := by decide
/-- Suspended records are excluded even while their text remains available. -/
example : statusAllowsSelection
    { source := "x", textContentAvailable := true, humanConfirmed := true,
      applicabilityStatus := .suspended, verifiedAt := "2026-01-01",
      validFrom := some 20200101, validTo := none, intervalVerified := true } 20260101 = false := by decide
/-- Superseded records are excluded. -/
example : statusAllowsSelection
    { source := "x", textContentAvailable := true, humanConfirmed := true,
      applicabilityStatus := .superseded, verifiedAt := "2026-01-01",
      validFrom := some 20200101, validTo := none, intervalVerified := true } 20260101 = false := by decide
/-- Unknown effective dates are not selectable until interval evidence is verified. -/
example : statusAllowsSelection
    { source := "x", textContentAvailable := true, humanConfirmed := true,
      applicabilityStatus := .applicable, verifiedAt := "2026-01-01",
      validFrom := none, validTo := none, intervalVerified := false } 20260101 = false := by decide
/-- Valid-interval boundaries are inclusive. -/
def boundedStatus : DocumentStatus :=
  { source := "x", textContentAvailable := true, humanConfirmed := true,
    applicabilityStatus := .applicable, verifiedAt := "2026-01-01",
    validFrom := some 20200101, validTo := some 20241231, intervalVerified := true }
example : statusAllowsSelection boundedStatus 20200101 = true := by decide
example : statusAllowsSelection boundedStatus 20241231 = true := by decide
example : statusAllowsSelection boundedStatus 20191231 = false := by decide
example : statusAllowsSelection boundedStatus 20250101 = false := by decide

end GlobalESGLean.Sources.Status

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

/-- YYYYMMDD calendar validation with a bounded year, month lengths, and Gregorian leap rule. -/
def validCalendarDate (date : Nat) : Bool :=
  let year := date / 10000
  let month := (date / 100) % 100
  let day := date % 100
  let leap := year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
  let daysInMonth := if month == 2 then (if leap then 29 else 28)
    else if month == 4 || month == 6 || month == 9 || month == 11 then 30 else 31
  year ≥ 1 && year ≤ 9999 && month ≥ 1 && month ≤ 12 && day ≥ 1 && day ≤ daysInMonth

/-- The interval requires actual YYYYMMDD calendar endpoints and ordered bounds. -/
def validInterval (s : DocumentStatus) : Bool :=
  (s.validFrom.map validCalendarDate |>.getD true) &&
    (s.validTo.map validCalendarDate |>.getD true) &&
    match s.validFrom, s.validTo with
    | some f, some t => decide (f ≤ t)
    | _, _ => true

/-- A string carries reviewable content when it contains a character other than
    common ASCII and Unicode whitespace (including NBSP, U+3000, and BOM). -/
def isSourceWhitespace (c : Char) : Bool :=
  let n := c.toNat
  n == 0x20 || (n >= 0x09 && n <= 0x0D) || n == 0x85 || n == 0xA0 ||
    n == 0x1680 || (n >= 0x2000 && n <= 0x200A) || n == 0x2028 ||
    n == 0x2029 || n == 0x202F || n == 0x205F || n == 0x3000 || n == 0xFEFF

def hasContent (s : String) : Bool :=
  s.data.any (fun c => !isSourceWhitespace c)

/-- Verification-time format gate: accepts YYYYMMDD or YYYY-MM-DD with a valid
    calendar date; anything else (including whitespace-only) fails. -/
def validVerifiedAt (s : String) : Bool :=
  let digitValue (c : Char) : Nat := c.toNat - 48
  if s.data.length == 8 then
    s.data.all (fun c => c.isDigit) &&
      validCalendarDate (s.data.foldl (fun acc c => acc * 10 + (c.toNat - 48)) 0)
  else if s.data.length == 10 && s.data[4]? == '-' && s.data[7]? == '-' &&
      s.data[0]!.isDigit && s.data[1]!.isDigit && s.data[2]!.isDigit && s.data[3]!.isDigit &&
      s.data[5]!.isDigit && s.data[6]!.isDigit && s.data[8]!.isDigit && s.data[9]!.isDigit then
    let y := digitValue s.data[0]! * 1000 + digitValue s.data[1]! * 100 +
      digitValue s.data[2]! * 10 + digitValue s.data[3]!
    let m := digitValue s.data[5]! * 10 + digitValue s.data[6]!
    let d := digitValue s.data[8]! * 10 + digitValue s.data[9]!
    validCalendarDate (y * 10000 + m * 100 + d)
  else
    false

/-- A reviewed, text-available applicable record is selectable only with verified interval evidence. -/
def verifiedForUse (s : DocumentStatus) : Prop :=
  hasContent s.source ∧ hasContent s.verifiedAt ∧ validVerifiedAt s.verifiedAt ∧
    s.humanConfirmed = true ∧
    s.textContentAvailable = true ∧ s.applicabilityStatus = .applicable ∧
    s.intervalVerified = true ∧ validInterval s = true

/-- Select a status for an as-of date; boundaries are inclusive. `verifiedAt` is
    the current verification timestamp; `asOf` is the historical query date —
    the distinction is deliberate. -/
def statusAllowsSelection (s : DocumentStatus) (asOf : Nat) : Bool :=
  validCalendarDate asOf && hasContent s.source && hasContent s.verifiedAt && validVerifiedAt s.verifiedAt &&
    s.humanConfirmed && s.textContentAvailable &&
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
example : validInterval { boundedStatus with validFrom := some 20230230 } = false := by decide
example : validCalendarDate 20230230 = false := by decide
example : validCalendarDate 20240229 = true := by decide
example : validCalendarDate 20230229 = false := by decide
example : validCalendarDate 20241350 = false := by decide
example : validCalendarDate 20241231 = true := by decide
example : statusAllowsSelection boundedStatus 20230230 = false := by decide
example : validInterval { boundedStatus with validTo := some 20241350 } = false := by decide
example : statusAllowsSelection boundedStatus 20250101 = false := by decide


/- B4-adjacent acceptance: whitespace-only source/verifiedAt and malformed
verification timestamps must not select a usable rule (re-verification plan,
item 05). -/
example : hasContent " x " = true := by decide
example : hasContent " " = false := by decide
example : hasContent "  　" = false := by decide
example : hasContent " " = false := by decide
example : hasContent "﻿" = false := by decide
example : validVerifiedAt "2026-01-01" = true := by decide
example : validVerifiedAt "20260101" = true := by decide
example : validVerifiedAt " " = false := by decide
example : validVerifiedAt "reviewed" = false := by decide
example : validVerifiedAt "2026-13-01" = false := by decide
example : validVerifiedAt "2023-02-29" = false := by decide
example : validVerifiedAt "2024-02-29" = true := by decide
example : statusAllowsSelection
    { boundedStatus with source := " ", verifiedAt := "2026-01-01" } 20200101 = false := by decide
example : statusAllowsSelection
    { boundedStatus with source := "x", verifiedAt := " " } 20200101 = false := by decide
example : statusAllowsSelection
    { boundedStatus with source := "x", verifiedAt := "reviewed" } 20200101 = false := by decide

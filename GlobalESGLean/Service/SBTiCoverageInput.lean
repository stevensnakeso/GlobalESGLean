import Lean
import GlobalESGLean.Standards.SBTi.Validation

/-! # SBTi external coverage intake
Provenance: SBTi Corporate Net-Zero Standard v1.1 (2023), p.50, C4/C6/R2. External coverage is an `Option Nat`, so absence is never silently interpreted as explicit zero. Applicability uses the existing bounded scope-share and exception inputs. This is screening, not official target validation.
-/
namespace GlobalESGLean.Service.SBTiCoverageInput

open GlobalESGLean.Standards.SBTi

inductive CoverageFinding where
  | notApplicable (reason : String)
  | applicabilityPending
  | missingCoverage
  | outOfRange (raw : Nat)
  | belowThreshold (value : Nat)
  | sufficient (value : Nat)
  deriving DecidableEq, Repr

/-- C6 intake preserves missing data, distinguishes the 40% trigger boundary, and rejects >100%.
    Numeric range validation comes FIRST: an out-of-range coverage value is reported
    even when the share is below the trigger line (rule-cases row 28 convention). -/
def evaluateC6 (shareBp : Nat) (fossilException : Option Bool) (coverageBp : Option Nat) : CoverageFinding :=
  if shareBp > 10000 then .outOfRange shareBp
  else match coverageBp with
    | some n =>
      if n > 10000 then .outOfRange n
      else if shareBp < 4000 then
        match fossilException with
        | none => .applicabilityPending
        | some true => assess n
        | some false => .notApplicable "below 40% scope-3 share and exception confirmed absent"
      else assess n
    | none =>
      if shareBp < 4000 then
        match fossilException with
        | none => .applicabilityPending
        | some true => .missingCoverage
        | some false => .notApplicable "below 40% scope-3 share and exception confirmed absent"
      else .missingCoverage
where
  assess (n : Nat) : CoverageFinding :=
    if n < 6700 then .belowThreshold n else .sufficient n

/-- Coverage checks do not rewrite Target.coverageBp or replace the existing pair validator.
    Whole-input consistency: the external share, exception state and coverage value must all
    agree with the validated input before the match is accepted. -/
def coverageInputMatches (shareBp : Nat) (fossilException : Option Bool)
    (coverageBp : Option Nat) (input : ValidationInput) : Bool :=
  let shareConsistent := match input.scope3Share with
    | .valid s => s.basisPoints == shareBp
    | .invalid _ => false
  let exceptionConsistent := input.fossilFuelSales == fossilException
  let coverageConsistent := match coverageBp with
    | none => input.nearTarget.coverageBp == 0 &&
        evaluateC6 shareBp fossilException coverageBp == .missingCoverage
    | some n => input.nearTarget.coverageBp == n
  shareConsistent && exceptionConsistent && coverageConsistent

#guard evaluateC6 3999 (some false) none = .notApplicable "below 40% scope-3 share and exception confirmed absent"
#guard evaluateC6 3999 none none = .applicabilityPending
#guard evaluateC6 3999 (some true) none = .missingCoverage
#guard evaluateC6 4000 (some false) none = .missingCoverage
#guard evaluateC6 4000 (some false) (some 0) = .belowThreshold 0
#guard evaluateC6 4000 (some false) (some 6699) = .belowThreshold 6699
#guard evaluateC6 4000 (some false) (some 6700) = .sufficient 6700
#guard evaluateC6 4000 (some false) (some 10000) = .sufficient 10000
#guard evaluateC6 3999 (some false) (some 10001) = .outOfRange 10001
#guard evaluateC6 3999 none (some 10001) = .outOfRange 10001
#guard evaluateC6 4000 (some false) (some 10001) = .outOfRange 10001
#guard evaluateC6 3999 none none = .applicabilityPending
#guard evaluateC6 3999 (some true) (some 6699) = .belowThreshold 6699

def oldInput := { pairInputAtCoverages 3999 0 9000 with fossilFuelSales := some false }
#guard coverageInputMatches 3999 (some false) (some 0) oldInput = true
#guard coverageInputMatches 3999 (some true) (some 0) oldInput = false
#guard coverageInputMatches 3999 none (some 0) oldInput = false

/-- A triggered C6 with absent coverage cannot produce the pair's qualifying C6 pass state. -/
theorem missing_triggered_coverage_not_qualified
    (share : Nat) (h : share ≥ 4000) (hBound : share ≤ 10000) :
    evaluateC6 share (some false) none = .missingCoverage := by
  simp only [evaluateC6, Nat.not_lt.mpr hBound, Nat.not_lt.mpr h]
  rfl

end GlobalESGLean.Service.SBTiCoverageInput

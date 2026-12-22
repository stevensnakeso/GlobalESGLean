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
  | undetermined (reason : String)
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

/-- P02-C6-001 denominator: reported volume plus eligible excluded volume, in the same unit.
    Missing either side keeps the denominator unevaluated (`none`); a zero denominator is a
    distinct, reportable state rather than a silent pass. -/
def c6Denominator (reported excluded : Option Nat) : Option Nat :=
  match reported, excluded with
  | some r, some x => some (r + x)
  | _, _ => none

/-- C6 coverage in basis points from covered volume and denominator. Truncating integer
    division is the documented convention: coverage 2 over denominator 3 gives 6666, not a
    pre-rounded 6700. A zero denominator yields `none` (undetermined), not 0. -/
def c6CoverageBp (covered denominator : Nat) : Option Nat :=
  if denominator == 0 then none else some (covered * 10000 / denominator)

/-- P02-C6-001 full intake: computes the denominator from reported + excluded volumes, the
    coverage in basis points, and the C4 trigger relationship. Distinguishes missing inputs,
    zero denominator, out-of-range coverage, missing target method (undetermined), double
    counting, and the 3999/4000 trigger boundary with exception unknown. -/
def evaluateC6Full (reported excluded covered : Option Nat)
    (targetMethod : Option String) (shareBp : Nat) (fossilException : Option Bool) :
    CoverageFinding :=
  if shareBp > 10000 then .outOfRange shareBp
  else
    let denom := c6Denominator reported excluded
    let triggered := shareBp >= 4000 || fossilException == some true
    let applicabilityUndetermined := shareBp < 4000 && fossilException == none
    if applicabilityUndetermined then .applicabilityPending
    else if not triggered then
      .notApplicable "below 40% scope-3 share and exception confirmed absent"
    else
      match denom, covered with
      | none, _ => .missingCoverage
      | _, none => .missingCoverage
      | some d, some c =>
        if d == 0 then .undetermined "zero denominator"
        else
          let n := (c6CoverageBp c d).getD 0
          if n > 10000 then .outOfRange n
          else if n < 6700 then .belowThreshold n
          else if c > (match reported with | some r => r | none => 0) then
            -- covered volume exceeds the reported volume: possible double counting
            .undetermined "covered volume exceeds reported volume; check double counting"
          else if targetMethod == none then .undetermined "target method missing"
          else .sufficient n

#guard c6Denominator (some 8000) (some 2000) = some 10000
#guard c6Denominator (some 8000) none = none
#guard c6Denominator none (some 2000) = none
#guard c6CoverageBp 6699 10000 = some 6699
#guard c6CoverageBp 6700 10000 = some 6700
#guard c6CoverageBp 2 3 = some 6666
#guard c6CoverageBp 5 0 = none
#guard evaluateC6Full (some 8000) (some 2000) (some 6699) (some "absolute") 4000 (some false) = .belowThreshold 6699
#guard evaluateC6Full (some 8000) (some 2000) (some 6700) (some "absolute") 4000 (some false) = .sufficient 6700
#guard evaluateC6Full (some 8000) (some 2000) none (some "absolute") 4000 (some false) = .missingCoverage
#guard evaluateC6Full none none (some 6700) (some "absolute") 4000 (some false) = .missingCoverage
#guard evaluateC6Full (some 8000) (some 2000) (some 10001) (some "absolute") 4000 (some false) = .outOfRange 10001
#guard evaluateC6Full (some 8000) (some 2000) (some 6700) none 4000 (some false) = .undetermined "target method missing"
#guard evaluateC6Full (some 8000) (some 2000) (some 6700) (some "absolute") 3999 none = .applicabilityPending
#guard evaluateC6Full (some 8000) (some 2000) (some 6700) (some "absolute") 3999 (some true) = .sufficient 6700
#guard evaluateC6Full (some 8000) (some 2000) (some 6700) (some "absolute") 3999 (some false) = .notApplicable "below 40% scope-3 share and exception confirmed absent"
#guard evaluateC6Full (some 9000) (some 1000) (some 6700) (some "absolute") 4000 (some false) = .sufficient 6700
#guard evaluateC6Full (some 6000) (some 4000) (some 6700) (some "absolute") 4000 (some false) = .undetermined "covered volume exceeds reported volume; check double counting"

end GlobalESGLean.Service.SBTiCoverageInput

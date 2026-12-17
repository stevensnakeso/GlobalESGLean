import GlobalESGLean.Basic

namespace GlobalESGLean.Assessment

/-- Separate machine-calculated conclusions from human attestations. -/
inductive ConclusionOrigin where
  | computed
  | humanDeclared
  deriving DecidableEq, Repr

/-- Five-valued assessment state: absence of a pass/fail is explicit. -/
inductive VerdictState where
  | notAssessed
  | notApplicable
  | insufficientEvidence
  | passed
  | failed
  deriving DecidableEq, Repr

/-- One rule-level outcome with stable rule key, evidence origin and explanation. -/
structure RuleVerdict where
  ruleId : String
  state : VerdictState
  origin : ConclusionOrigin
  reason : String
  deriving Repr

/-- Every outcome preserves its reason; unknown/evidence-limited outcomes do not
    collapse into success. -/
def hasPassed (v : RuleVerdict) : Bool := v.state == VerdictState.passed

example : hasPassed
    { ruleId := "C1", state := VerdictState.insufficientEvidence,
      origin := ConclusionOrigin.humanDeclared, reason := "boundary evidence missing" } = false := by decide

end GlobalESGLean.Assessment

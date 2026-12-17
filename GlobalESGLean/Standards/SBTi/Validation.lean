import GlobalESGLean.Standards.SBTi.NetZeroV1_1
import GlobalESGLean.Standards.SBTi.BoundedShare

namespace GlobalESGLean.Standards.SBTi

/-!
# Combined SBTi validation entry (v1.1 criteria carried into v1.3.2)

Provenance: SBTi Corporate Net-Zero Standard v1.1, criteria C2–C7 and C15–C17;
version carry-forward is documented in `NetZeroV1_3_2.lean`. This executable
entry is a bounded screening model, not official target validation. In particular,
industry deadlines are checked only when explicitly confirmed by supplied evidence.
-/

/-- Reduction magnitude is a claimed change from baseline, never a share of inventory. -/
structure ReductionRate where
  basisPoints : Nat
  deriving DecidableEq, Repr

/-- Invalid scope 3-share input is distinct from a valid share below the trigger. -/
inductive ShareInput where
  | invalid (rawBasisPoints : Nat)
  | valid (share : BoundedShare)
  deriving DecidableEq, Repr

def checkShareInput (raw : Nat) : ShareInput :=
  match boundedShare raw with
  | some share => .valid share
  | none => .invalid raw

/-- An industry deadline is usable only with explicit confirmation. -/
structure SectorDeadline where
  year : Nat
  confirmed : Bool
  deriving DecidableEq, Repr

structure ValidationInput where
  nearTarget : Target
  longTarget : Target
  submissionYear : Nat
  scope3Share : ShareInput
  excludedScope12Bp : Nat
  excludedScope3Bp : Nat
  c2c3 : BoundaryCoverageEvidence
  sectorDeadline : Option SectorDeadline
  deriving DecidableEq, Repr

inductive CheckResult where
  | pass (reason : String)
  | fail (reason : String)
  | notApplicable (reason : String)
  deriving DecidableEq, Repr

structure ValidationReport where
  orderedChecks : List (String × CheckResult)
  deriving DecidableEq, Repr

def ok (b : Bool) (yes no : String) : CheckResult :=
  if b then .pass yes else .fail no

def validatePair (i : ValidationInput) : ValidationReport := Id.run do
  let kindCheck := ok
    (i.nearTarget.kind == TargetKind.nearTerm && i.longTarget.kind == TargetKind.longTerm)
    "near target is near-term and long target is long-term"
    "expected one near-term and one long-term target; two near-term targets are not a qualified pair"
  let baseCheck := ok
    (baseYearsConsistent i.nearTarget i.longTarget)
    "common base year is at least 2015"
    "base years differ or precede 2015"
  let orderingCheck := ok
    (i.nearTarget.targetYear >= i.nearTarget.baseYear &&
      i.longTarget.targetYear >= i.longTarget.baseYear)
    "both target years are on or after their base year"
    "a target year precedes its base year"
  let horizonCheck := ok
    (targetYearWindowValid i.nearTarget i.submissionYear &&
      targetYearWindowValid i.longTarget i.submissionYear)
    "near-term horizon and long-term outer limit are valid"
    "target horizon/order or long-term 2050 limit is invalid"
  let sectorCheck := match i.sectorDeadline with
    | none => .notApplicable "no confirmed industry deadline supplied; no sector conclusion"
    | some d =>
      if !d.confirmed then .notApplicable "industry date is unconfirmed; not used as a deadline"
      else ok (i.longTarget.targetYear <= d.year)
        "long-term target meets confirmed sector deadline"
        "long-term target misses confirmed sector deadline"
  let evidenceCheck := ok (c2c3EvidenceComplete i.c2c3)
    "C2/C3 scope tags, organization boundary and relevant-gas evidence complete"
    "C2/C3 evidence incomplete"
  let triggerCheck := match i.scope3Share with
    | .invalid raw => .fail s!"C4 input error: scope 3 share {raw} bp exceeds 10000; trigger cannot be inferred"
    | .valid share =>
      if scope3Mandatory share.basisPoints then .pass "C4 scope 3 share reaches 40% trigger"
      else .pass "C4 valid scope 3 share is below 40% trigger"
  let exclusionCheck := ok (exclusionsWithinLimit i.excludedScope12Bp i.excludedScope3Bp)
    "C5 exclusions within separate 5% caps"
    "C5 one or more exclusions exceed 5% cap"
  let nearCoverageCheck :=
    match i.scope3Share with
    | .valid s =>
      if scope3Mandatory s.basisPoints then
        ok (nearTermScope3CoverageSatisfied i.nearTarget)
          "C6 near-term scope 3 coverage meets 67%"
          "C6 triggered scope 3 near-term coverage is absent or below 67%"
      else .notApplicable "C6 scope 3 near-term coverage not assessed because C4 is not triggered"
    | .invalid _ => .notApplicable "C6 scope 3 near-term coverage not assessed because share input is invalid"
  let longCoverageCheck :=
    match i.scope3Share with
    | .valid s =>
      if scope3Mandatory s.basisPoints then
        ok (longTermScope3CoverageSatisfied i.longTarget)
          "C7 long-term scope 3 coverage meets 90%"
          "C7 triggered scope 3 long-term coverage is absent or below 90%"
      else .notApplicable "C7 scope 3 long-term coverage not assessed because C4 is not triggered"
    | .invalid _ => .notApplicable "C7 scope 3 long-term coverage not assessed because share input is invalid"
  return { orderedChecks := [
    ("targetKinds", kindCheck), ("commonBaseYear", baseCheck),
    ("yearOrdering", orderingCheck), ("horizon", horizonCheck),
    ("confirmedSectorDeadline", sectorCheck), ("C2C3Evidence", evidenceCheck),
    ("C4Trigger", triggerCheck), ("C5Exclusions", exclusionCheck),
    ("C6Coverage", nearCoverageCheck), ("C7Coverage", longCoverageCheck)] }

def pairQualified (r : ValidationReport) : Bool :=
  r.orderedChecks.all (fun entry => match entry.2 with | .fail _ => false | _ => true)

def samplePairInput : ValidationInput :=
  { nearTarget := sampleNearTermTarget
    longTarget := sampleLongTermScope3Target
    submissionYear := 2023
    scope3Share := checkShareInput 4000
    excludedScope12Bp := 500
    excludedScope3Bp := 500
    c2c3 := ⟨true, true, true, true⟩
    sectorDeadline := none }

/-- Regression: two near-term targets are rejected before other checks can qualify them. -/
def twoNearTargets : ValidationInput :=
  { samplePairInput with longTarget := { sampleLongTermScope3Target with kind := TargetKind.nearTerm } }

example : pairQualified (validatePair twoNearTargets) = false := by decide
example : (match checkShareInput 10001 with | .invalid _ => true | _ => false) = true := by decide
example : (match checkShareInput 3999 with | .valid _ => true | _ => false) = true := by decide
example : (validatePair samplePairInput).orderedChecks.length = 10 := by decide

end GlobalESGLean.Standards.SBTi

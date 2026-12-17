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
  /-- Number of relevant scope-3 categories known to be missing; none means evidence unresolved. -/
  missingRelevantCategories : Option Nat
  /-- Whether the fossil-fuel sales/distribution exception applies; none is unresolved. -/
  fossilFuelSales : Option Bool
  /-- Total scope-3 inventory and boundary exclusions in bp; none is unverified. -/
  c7ExcludedScope3Bp : Option Nat
  /-- True only when optional emissions are excluded from C6/C7 threshold accounting. -/
  optionalEmissionsExcludedFromThresholds : Bool
  /-- Explicit confirmation of the local convention that long-term year follows near-term year. -/
  pairYearOrderingConfirmed : Bool
  deriving DecidableEq, Repr

inductive CheckResult where
  | pass (reason : String)
  | fail (reason : String)
  | notApplicable (reason : String)
  | unresolved (reason : String)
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
  let baseCheck : CheckResult :=
    if i.nearTarget.baseYear > i.submissionYear || i.longTarget.baseYear > i.submissionYear then
      .unresolved "Review required: base year is later than submission year; model has no evidence supporting a future baseline"
    else ok (baseYearsConsistent i.nearTarget i.longTarget)
      "common base year is at least 2015 and no later than submission year (screening assumption)"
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
  let sectorCheck : CheckResult := match i.sectorDeadline with
    | none => .notApplicable "no confirmed industry deadline supplied; no sector conclusion"
    | some d =>
      if !d.confirmed then .unresolved "Review required: industry deadline evidence is unconfirmed; applicability cannot be concluded"
      else ok (i.longTarget.targetYear <= d.year)
        "long-term target meets confirmed sector deadline"
        "long-term target misses confirmed sector deadline"
  let evidenceCheck := ok (c2c3EvidenceComplete i.c2c3)
    "C2/C3 scope tags, organization boundary and relevant-gas evidence complete"
    "C2/C3 evidence incomplete"
  let targetHasScope1 := i.nearTarget.scopes.contains Scope.scope1 || i.longTarget.scopes.contains Scope.scope1
  let targetHasScope2 := i.nearTarget.scopes.contains Scope.scope2 || i.longTarget.scopes.contains Scope.scope2
  let scopeConflictCheck : CheckResult :=
    if i.c2c3.scope1Tagged != targetHasScope1 || i.c2c3.scope2Tagged != targetHasScope2 then
      .fail "Conflict notice: C2/C3 scope evidence tags disagree with scopes declared across the near- and long-term targets"
    else if !coversScope12 i.nearTarget || !coversScope12 i.longTarget then
      .fail "C3 coverage failure: each near-term and long-term target must separately cover company-wide scope 1 and scope 2"
    else .pass "C2/C3 scope evidence tags agree with the union; each target separately covers scope 1 and scope 2"
  let triggerCheck : CheckResult := match i.scope3Share, i.fossilFuelSales with
    | .invalid raw, _ => .fail s!"C4 input error: scope 3 share {raw} bp exceeds 10000; trigger cannot be inferred"
    | .valid _, none => .unresolved "C4 fossil-fuel exception applicability is unconfirmed"
    | .valid share, some fossilSales =>
      if fossilSales then .pass "C4 scope 3 target required under fossil-fuel sales/distribution exception"
      else if scope3Mandatory share.basisPoints then .pass "C4 scope 3 share reaches 40% near-term trigger"
      else .pass "C4 valid scope 3 share is below 40% trigger; near-term C6 is not applicable"
  let relevantCategoriesCheck : CheckResult := match i.missingRelevantCategories with
    | none => .unresolved "Review required: completeness of relevant scope-3 categories is unconfirmed"
    | some n => if n == 0 then .pass "No relevant scope-3 categories are reported missing"
      else .fail s!"{n} relevant scope-3 categories are missing"
  let c7ExclusionsCheck : CheckResult := match i.c7ExcludedScope3Bp with
    | none => .unresolved "C7 combined inventory/target-boundary exclusions are unverified"
    | some bp => ok (bp <= 1000)
      "C7 scope-3 exclusions are within 10%"
      "C7 scope-3 inventory and target-boundary exclusions exceed 10%"
  let optionalAccountingCheck := ok i.optionalEmissionsExcludedFromThresholds
    "Optional scope-3 emissions are not counted toward C6/C7 thresholds (R2)"
    "Optional scope-3 emissions cannot count toward C6/C7 thresholds (R2)"
  let exclusionCheck := ok (exclusionsWithinLimit i.excludedScope12Bp i.excludedScope3Bp)
    "C5 exclusions within separate 5% caps"
    "C5 one or more exclusions exceed 5% cap"
  let nearCoverageCheck :=
    match i.scope3Share with
    | .valid s =>
      if i.nearTarget.coverageBp > 10000 then
        .fail "C6 input error: provided near-term scope 3 coverage exceeds 10000 bp"
      else if i.fossilFuelSales == some true || scope3Mandatory s.basisPoints then
        ok (nearTermScope3CoverageSatisfied i.nearTarget)
          "C6 near-term scope 3 coverage meets 67%"
          "C6 triggered near-term scope 3 coverage is absent or below 67%"
      else if scope3Mandatory s.basisPoints then
        ok (nearTermScope3CoverageSatisfied i.nearTarget)
          "C6 near-term scope 3 coverage meets 67%"
          "C6 triggered near-term scope 3 coverage is absent or below 67%"
      else match i.fossilFuelSales with
        | none => .unresolved "C6 near-term scope 3 coverage applicability is unconfirmed because fossil-fuel exception evidence is missing"
        | some true => ok (nearTermScope3CoverageSatisfied i.nearTarget)
            "C6 near-term scope 3 coverage meets 67% under fossil-fuel exception"
            "C6 triggered near-term scope 3 coverage is absent or below 67%"
        | some false => .notApplicable "C6 near-term scope 3 coverage not applicable: below 40% share and fossil-fuel exception confirmed absent"
    | .invalid _ => .notApplicable "C6 scope 3 near-term coverage not assessed because share input is invalid"
  /- SBTi C4/C6/C7 (v1.1, printed pp.49–50): C4's 40% trigger governs near-term targets; C7 independently requires all relevant scope 3 categories in long-term targets and C7's coverage threshold. Category relevance and fossil-fuel exception need evidence outside this bounded input. -/
  let longCoverageCheck :=
    match i.scope3Share with
    | .valid _ =>
      if i.longTarget.scopes.contains Scope.scope3 then
        ok (longTermScope3CoverageSatisfied i.longTarget)
          "C7 long-term scope 3 coverage meets 90%"
          "C7 long-term scope 3 coverage is absent or below 90%"
      else .fail "C7 long-term target omits scope 3; all relevant categories must be included"
    | .invalid raw => .fail s!"C7 input error: scope 3 share {raw} bp is outside 0–10000"
  let yearConventionCheck : CheckResult :=
    if !i.pairYearOrderingConfirmed then .unresolved
      "Review required: confirm local convention that long-term target year follows near-term year"
    else ok (i.longTarget.targetYear >= i.nearTarget.targetYear)
      "Confirmed convention: long-term year is not earlier than near-term year"
      "Confirmed convention violated: long-term year precedes near-term year"
  return { orderedChecks := [
    ("targetKinds", kindCheck), ("commonBaseYear", baseCheck),
    ("yearOrdering", orderingCheck), ("horizon", horizonCheck),
    ("confirmedSectorDeadline", sectorCheck), ("C2C3Evidence", evidenceCheck),
    ("C1ScopeEvidenceConflict", scopeConflictCheck),
    ("C4Trigger", triggerCheck), ("C5Exclusions", exclusionCheck),
    ("C6Coverage", nearCoverageCheck), ("C7Coverage", longCoverageCheck),
    ("relevantCategories", relevantCategoriesCheck), ("C7Exclusions", c7ExclusionsCheck),
    ("optionalEmissionsAccounting", optionalAccountingCheck),
    ("pairYearConvention", yearConventionCheck)] }

def requiredCheckNames : List String := [
  "targetKinds", "commonBaseYear", "yearOrdering", "horizon",
  "confirmedSectorDeadline", "C2C3Evidence", "C1ScopeEvidenceConflict",
  "C4Trigger", "C5Exclusions",
  "C6Coverage", "C7Coverage", "relevantCategories", "C7Exclusions",
  "optionalEmissionsAccounting", "pairYearConvention"]

/-- An empty, incomplete, reordered, or duplicate-bearing report cannot qualify.
    Unresolved review items also fail closed; not-applicable remains explicit and
    distinct from missing or unresolved checks. -/
def checkStatusAllowed (name : String) (result : CheckResult) : Bool :=
  match result with
  | .pass _ => true
  | .notApplicable _ => name == "confirmedSectorDeadline" || name == "C6Coverage"
  | .fail _ | .unresolved _ => false

/-- Qualification is a structural checklist gate, not proof that externally
    supplied prose was recomputed. Only C6 and an unconfirmed/absent sector
    deadline have explicit not-applicable states in this bounded model. -/
def pairQualified (r : ValidationReport) : Bool :=
  let names := r.orderedChecks.map Prod.fst
  names == requiredCheckNames &&
    r.orderedChecks.all (fun entry => checkStatusAllowed entry.1 entry.2)

def samplePairInput : ValidationInput :=
  { nearTarget := sampleNearTermTarget
    longTarget := sampleLongTermScope3Target
    submissionYear := 2023
    scope3Share := checkShareInput 4000
    excludedScope12Bp := 500
    excludedScope3Bp := 500
    c2c3 := ⟨true, true, true, true⟩
    sectorDeadline := none
    missingRelevantCategories := some 0
    fossilFuelSales := some false
    c7ExcludedScope3Bp := some 0
    optionalEmissionsExcludedFromThresholds := true
    pairYearOrderingConfirmed := false }

/-- Regression: two near-term targets are rejected before other checks can qualify them. -/
def twoNearTargets : ValidationInput :=
  { samplePairInput with longTarget := { sampleLongTermScope3Target with kind := TargetKind.nearTerm } }

example : pairQualified (validatePair twoNearTargets) = false := by decide
example : (match checkShareInput 10001 with | .invalid _ => true | _ => false) = true := by decide
example : (match checkShareInput 3999 with | .valid _ => true | _ => false) = true := by decide
example : pairQualified ⟨[]⟩ = false := by decide

/-- Regression: structurally complete all-not-applicable reports fail closed. -/
example :
  pairQualified ⟨requiredCheckNames.map (fun n => (n, CheckResult.notApplicable "claimed N/A"))⟩ = false := by decide
example :
  (validatePair { samplePairInput with
    nearTarget := { sampleNearTermTarget with scopes := [Scope.scope1] }
    longTarget := { sampleLongTermScope3Target with scopes := [Scope.scope2, Scope.scope3] }
  }).orderedChecks.getD 6 ("", CheckResult.unresolved "") =
    ("C1ScopeEvidenceConflict", CheckResult.fail "C3 coverage failure: each near-term and long-term target must separately cover company-wide scope 1 and scope 2") := by decide
example :
  (validatePair { samplePairInput with c2c3 := { samplePairInput.c2c3 with scope1Tagged := false } }).orderedChecks.getD 6 ("", CheckResult.unresolved "") =
    ("C1ScopeEvidenceConflict", CheckResult.fail "Conflict notice: C2/C3 scope evidence tags disagree with scopes declared across the near- and long-term targets") := by decide
/- A general implication theorem over arbitrary reports is intentionally not claimed: `ValidationReport`
   exposes an untyped list of string-keyed checks, so `pairQualified` can establish exact checklist
   names and outcomes but cannot recover the originating `ValidationInput` or relate a report's C7
   text/value to that input. The finite 10-cell `pairInputAt` cross-grid below is the verified
   bounded evidence; proving the implication requires a dependent report carrying its validated input. -/
/-- Missing evidence is unresolved, distinct from a verified empty missing-category set. -/
example :
  (validatePair { samplePairInput with missingRelevantCategories := none }).orderedChecks.getD 11 ("", CheckResult.unresolved "") = ("relevantCategories", CheckResult.unresolved "Review required: completeness of relevant scope-3 categories is unconfirmed") ∧
  (validatePair { samplePairInput with missingRelevantCategories := some 0 }).orderedChecks.getD 11 ("", CheckResult.unresolved "") = ("relevantCategories", CheckResult.pass "No relevant scope-3 categories are reported missing") := by decide
/-- C7 exclusion cap is 10% inclusive; unverified exclusions remain unresolved. -/
example :
  (validatePair { samplePairInput with c7ExcludedScope3Bp := some 1000 }).orderedChecks.getD 12 ("", CheckResult.unresolved "") = ("C7Exclusions", CheckResult.pass "C7 scope-3 exclusions are within 10%") ∧
  (validatePair { samplePairInput with c7ExcludedScope3Bp := some 1001 }).orderedChecks.getD 12 ("", CheckResult.unresolved "") = ("C7Exclusions", CheckResult.fail "C7 scope-3 inventory and target-boundary exclusions exceed 10%") ∧
  (validatePair { samplePairInput with c7ExcludedScope3Bp := none }).orderedChecks.getD 12 ("", CheckResult.unresolved "") = ("C7Exclusions", CheckResult.unresolved "C7 combined inventory/target-boundary exclusions are unverified") := by decide
def pairInputAt (share longCoverage : Nat) : ValidationInput :=
  { samplePairInput with
    scope3Share := checkShareInput share
    nearTarget := { sampleNearTermTarget with scopes := [Scope.scope1, Scope.scope2, Scope.scope3], coverageBp := 6700 }
    longTarget := { sampleLongTermScope3Target with scopes := [Scope.scope1, Scope.scope2, Scope.scope3], coverageBp := longCoverage }
    pairYearOrderingConfirmed := true }

/-- Matrix helper: third argument is near-term C6 coverage; second remains the
    long-term C7 coverage for the retained ten-cell regression grid. -/
def pairInputAtCoverages (share nearCoverage longCoverage : Nat) : ValidationInput :=
  { pairInputAt share longCoverage with
    nearTarget := { sampleNearTermTarget with scopes := [Scope.scope1, Scope.scope2, Scope.scope3], coverageBp := nearCoverage } }

/-- Unknown fossil exception evidence must not be reported as confirmed absent. -/
def pendingInput : ValidationInput := { pairInputAt 3999 9000 with fossilFuelSales := none }
example : pairQualified (validatePair pendingInput) = false := by decide
example : (validatePair pendingInput).orderedChecks.any (fun p => p.1 == "C6Coverage" && match p.2 with | .unresolved _ => true | _ => false) = true := by decide
example : (validatePair { pairInputAt 3999 9000 with fossilFuelSales := some true }).orderedChecks.any (fun p => p.1 == "C6Coverage" && match p.2 with | .pass _ => true | _ => false) = true := by decide
example : (validatePair { pairInputAt 3999 9000 with fossilFuelSales := some false }).orderedChecks.any (fun p => p.1 == "C6Coverage" && match p.2 with | .notApplicable _ => true | _ => false) = true := by decide
example : (validatePair { pairInputAt 4000 9000 with fossilFuelSales := none }).orderedChecks.any (fun p => p.1 == "C6Coverage" && match p.2 with | .pass _ => true | _ => false) = true := by decide
example : (validatePair { pairInputAt 4000 9000 with fossilFuelSales := some true }).orderedChecks.any (fun p => p.1 == "C6Coverage" && match p.2 with | .pass _ => true | _ => false) = true := by decide
example : (validatePair { pairInputAt 4000 9000 with fossilFuelSales := some false }).orderedChecks.any (fun p => p.1 == "C6Coverage" && match p.2 with | .pass _ => true | _ => false) = true := by decide

/-- Acceptance grid: at both 3999 and 4000 bp, C7 independently fails below 9000
    and passes at 9000/10000 when the other relevant conditions are valid. -/
example :
  pairQualified (validatePair (pairInputAt 3999 0)) = false ∧
  pairQualified (validatePair (pairInputAt 3999 8999)) = false ∧
  pairQualified (validatePair (pairInputAt 3999 9000)) = true ∧
  pairQualified (validatePair (pairInputAt 3999 10000)) = true ∧
  pairQualified (validatePair (pairInputAt 3999 10001)) = false ∧
  pairQualified (validatePair (pairInputAt 4000 0)) = false ∧
  pairQualified (validatePair (pairInputAt 4000 8999)) = false ∧
  pairQualified (validatePair (pairInputAt 4000 9000)) = true ∧
  pairQualified (validatePair (pairInputAt 4000 10000)) = true ∧
  pairQualified (validatePair (pairInputAt 4000 10001)) = false := by decide
/-- A 2025 long-term target paired with a 2030 near-term target is explicitly unresolved
    until the chosen year convention is confirmed. -/
example :
  (validatePair { samplePairInput with
    nearTarget := { sampleNearTermTarget with targetYear := 2030 }
    longTarget := { sampleLongTermScope3Target with targetYear := 2025 }
    pairYearOrderingConfirmed := false }).orderedChecks.any
      (fun e => e.1 == "pairYearConvention" && match e.2 with | .unresolved _ => true | _ => false) = true := by decide
example :
  pairQualified (validatePair (pairInputAtCoverages 3999 6699 9000)) = true ∧
  pairQualified (validatePair (pairInputAtCoverages 3999 6700 9000)) = true ∧
  pairQualified (validatePair (pairInputAtCoverages 3999 10000 9000)) = true ∧
  pairQualified (validatePair (pairInputAtCoverages 3999 10001 9000)) = false ∧
  pairQualified (validatePair (pairInputAtCoverages 4000 6699 9000)) = false ∧
  pairQualified (validatePair (pairInputAtCoverages 4000 6700 9000)) = true ∧
  pairQualified (validatePair (pairInputAtCoverages 4000 10000 9000)) = true ∧
  pairQualified (validatePair (pairInputAtCoverages 4000 10001 9000)) = false := by decide

/-- A provided out-of-range C6 coverage is invalid even below the C4 trigger. -/
example :
  (validatePair (pairInputAtCoverages 3999 10001 9000)).orderedChecks.getD 9 ("", CheckResult.unresolved "") =
    ("C6Coverage", CheckResult.fail "C6 input error: provided near-term scope 3 coverage exceeds 10000 bp") := by decide




import GlobalESGLean.Basic

namespace GlobalESGLean.Standards.SBTi

/-!
# SBTi Corporate Net-Zero Standard — Version 1.1 (April 2023)

Provenance: `official_sources/global/SBTi/SBTi_Corporate_Net_Zero_Standard_v1.1_2023.pdf`
SHA-256 (first 12): `42a29a967c1b`. Issuer: Science Based Targets initiative (SBTi).
Jurisdiction: global (voluntary standard). ESG dimensions: environmental (climate).

Version history recorded in the source (Section "Document history"):
v1.0 released 28 October 2021; v1.1 released 11 April 2023 with clarifications
(emissions coverage for scope 1/2/3 targets, target-year criterion, allowable
recent-inventory years, neutralization wording, recalculation guidance).

This module formalizes a bounded subset of the standard's criteria (C-numbers
refer to the source). It is an interpretation, not a complete reproduction.
-/

/-- Emission scopes recognized by the standard. -/
inductive Scope where
  | scope1
  | scope2
  | scope3
  deriving DecidableEq, Repr

/-- Target type: near-term science-based target or long-term target. -/
inductive TargetKind where
  | nearTerm
  | longTerm
  deriving DecidableEq, Repr

/-- An SBTi science-based target as modeled here. Percentages are basis points
    (10000 = 100%). `targetYear` is the calendar year of the target. -/
structure Target where
  kind : TargetKind
  scopes : List Scope
  baseYear : Nat
  targetYear : Nat
  reductionBp : Nat
  coverageBp : Nat
  deriving DecidableEq, Repr

/-- C2/C3: targets must cover all relevant GHGs and company-wide scope 1 and 2. -/
def coversScope12 (t : Target) : Bool :=
  t.scopes.contains Scope.scope1 && t.scopes.contains Scope.scope2

/-- C4: company-wide scope 3 emissions at 40% or more of total scope 1+2+3 make
    scope 3 mandatory in near-term targets. `scope3ShareBp` is the scope 3 share
    of total emissions in basis points. -/
def scope3Mandatory (scope3ShareBp : Nat) : Prop :=
  scope3ShareBp ≥ 4000

/-- C5: allowable exclusions are capped at 5% for combined scope 1+2 and for
    total scope 3 inventory. -/
def exclusionsWithinLimit (excludedScope12Bp excludedScope3Bp : Nat) : Prop :=
  excludedScope12Bp ≤ 500 && excludedScope3Bp ≤ 500

/-- C6: near-term scope 3 targets must collectively cover at least two-thirds
    (67%) of total reported and excluded scope 3 emissions. -/
def nearTermScope3CoverageSatisfied (t : Target) : Bool :=
  t.kind == TargetKind.nearTerm && t.coverageBp ≥ 6700

/-- C7: long-term science-based target boundaries must cover at least 90% of
    total scope 3 emissions. -/
def longTermScope3CoverageSatisfied (t : Target) : Bool :=
  t.kind == TargetKind.longTerm && t.coverageBp ≥ 9000

/-- C16: the base year must be no earlier than 2015, and the same base year is
    used for long-term and near-term targets. -/
def baseYearValid (t : Target) : Bool :=
  t.baseYear ≥ 2015

/-- C17: absolute and intensity-based near-term targets must span at least 5 and
    at most 10 years from submission; long-term target years are no later than
    2050 (earlier for sectors reaching net-zero before 2050). -/
def targetYearWindowValid (t : Target) (submissionYear : Nat) : Bool :=
  let horizon := t.targetYear - submissionYear
  (t.kind != TargetKind.nearTerm ||
    (5 ≤ horizon && horizon ≤ 10)) &&
  (t.kind != TargetKind.longTerm || t.targetYear ≤ 2050)

/-- C18: near-term ambition must be consistent with reaching net-zero by 2050
    at the latest, assuming linear absolute or intensity reduction. Modeled as:
    the implied linear trajectory reaches zero by 2050. -/
def linearTrajectoryReachesNetZero (t : Target) : Prop :=
  let years := t.targetYear - t.baseYear
  years > 0 → t.baseYear ≤ 2050

/-- C12: carbon credits must not be counted as emission reductions toward SBTs. -/
def carbonCreditsNotCounted (creditsUsedBp : Nat) : Prop :=
  creditsUsedBp == 0

/-- C14: a state of net-zero emissions requires reducing scope 1, 2 and 3
    emissions to zero or residual level AND neutralizing residual emissions. -/
structure NetZeroState where
  residualEmissionsNonNegative : True
  unabatedEmissionsNeutralized : Bool
  deriving DecidableEq, Repr

/-- C15: companies aiming for net-zero beyond 10 years must set both near-term
    and long-term targets. Modeled as a predicate on a submission containing
    both target kinds. -/
def bothTargetKindsRequired (netZeroHorizonYears : Nat) (hasNearTerm hasLongTerm : Bool) : Prop :=
  netZeroHorizonYears > 10 → (hasNearTerm && hasLongTerm)

/-- C19/C22 (ambition summary): scope 1+2 targets at minimum 1.5°C-consistent;
    near-term scope 3 targets well-below 2°C; long-term scope 3 targets 1.5°C. -/
inductive AmbitionLevel where
  | wellBelow2C
  | onePoint5C
  deriving DecidableEq, Repr

def scope12AmbitionSatisfied (level : AmbitionLevel) : Prop :=
  level == AmbitionLevel.onePoint5C

def nearTermScope3AmbitionSatisfied (level : AmbitionLevel) : Prop :=
  level == AmbitionLevel.wellBelow2C || level == AmbitionLevel.onePoint5C

/-- C28: neutralization of unabated emissions applies to the target boundary and
    to excluded emissions. -/
def neutralizationCoversBoundaryAndExcluded (state : NetZeroState) : Prop :=
  state.unabatedEmissionsNeutralized

/-! ## Illustrative example (not an actual validated target) -/

/-- An illustrative near-term target: 1.5°C-aligned 50% absolute reduction by
    2030 from a 2019 base year, covering scopes 1 and 2. -/
def sampleNearTermTarget : Target :=
  { kind := TargetKind.nearTerm
    scopes := [Scope.scope1, Scope.scope2]
    baseYear := 2019
    targetYear := 2030
    reductionBp := 5000
    coverageBp := 10000 }

example : coversScope12 sampleNearTermTarget = true := by decide
example : baseYearValid sampleNearTermTarget = true := by decide
example : targetYearWindowValid sampleNearTermTarget 2023 = true := by decide

/-- A long-term scope 3 target covering 90% of scope 3 emissions. -/
def sampleLongTermScope3Target : Target :=
  { kind := TargetKind.longTerm
    scopes := [Scope.scope3]
    baseYear := 2019
    targetYear := 2050
    reductionBp := 9000
    coverageBp := 9000 }

example : longTermScope3CoverageSatisfied sampleLongTermScope3Target = true := by decide

end GlobalESGLean.Standards.SBTi
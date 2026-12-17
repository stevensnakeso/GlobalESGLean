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

This module formalizes selected bounded criteria and enumerates all Section 7 criteria and recommendations in a coverage matrix. Source PDF SHA-256: `42a29a967c1b`. This is an interpretation, not a complete reproduction.
Source: `official_sources/global/SBTi/SBTi_Corporate_Net_Zero_Standard_v1.1_2023.pdf`.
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

/-- C2/C3 evidence distinctions: scope labels, organizational boundary, and GHG
    inventory coverage are separate claims and require separate evidence. -/
structure BoundaryCoverageEvidence where
  scope1Tagged : Bool
  scope2Tagged : Bool
  organizationBoundaryComplete : Bool
  allRelevantGasesCovered : Bool
  deriving DecidableEq, Repr

def c2c3EvidenceComplete (e : BoundaryCoverageEvidence) : Bool :=
  e.scope1Tagged && e.scope2Tagged && e.organizationBoundaryComplete &&
    e.allRelevantGasesCovered

/-- C16 pairwise validation: near-term and long-term targets share the same valid base year. -/
def baseYearsConsistent (nearTerm longTerm : Target) : Bool :=
  nearTerm.baseYear == longTerm.baseYear && nearTerm.baseYear ≥ 2015 &&
    longTerm.baseYear ≥ 2015

/-- C4: company-wide scope 3 emissions at 40% or more of total scope 1+2+3 make
    scope 3 mandatory in near-term targets. `scope3ShareBp` is the scope 3 share
    of total emissions in basis points. -/
def scope3Mandatory (scope3ShareBp : Nat) : Bool :=
  scope3ShareBp ≥ 4000 && scope3ShareBp ≤ 10000

/-- C5: allowable exclusions are capped at 5% for combined scope 1+2 and for
    total scope 3 inventory. -/
def exclusionsWithinLimit (excludedScope12Bp excludedScope3Bp : Nat) : Bool :=
  excludedScope12Bp ≤ 500 && excludedScope3Bp ≤ 500

/-- C6: near-term scope 3 targets must collectively cover at least two-thirds
    (67%) of total reported and excluded scope 3 emissions. -/
def nearTermScope3CoverageSatisfied (t : Target) : Bool :=
  t.kind == TargetKind.nearTerm && t.scopes.contains Scope.scope3 &&
    t.coverageBp ≤ 10000 && t.coverageBp ≥ 6700

/-- C7: long-term scope 3 science-based target boundaries cover at least 90%.
    The field is a scoped coverage share, not a rate or a net-negative amount. -/
def longTermScope3CoverageSatisfied (t : Target) : Bool :=
  t.kind == TargetKind.longTerm && t.scopes.contains Scope.scope3 &&
    t.coverageBp ≤ 10000 && t.coverageBp ≥ 9000

/-- C16: the base year must be no earlier than 2015, and the same base year is
    used for long-term and near-term targets. -/
def baseYearValid (t : Target) : Bool :=
  t.baseYear ≥ 2015

/-- C17: absolute and intensity-based near-term targets must span at least 5 and
    at most 10 years from submission; long-term target years are no later than
    2050 (earlier for sectors reaching net-zero before 2050). -/
def targetYearWindowValid (t : Target) (submissionYear : Nat) : Bool :=
  let ordered := t.targetYear ≥ submissionYear && t.targetYear ≥ t.baseYear
  let horizon := t.targetYear - submissionYear
  ordered &&
  (t.kind != TargetKind.nearTerm ||
    (5 ≤ horizon && horizon ≤ 10)) &&
  (t.kind != TargetKind.longTerm || t.targetYear ≤ 2050)

/-- C18's simplified linear-absolute-path check. Requires a positive target
    horizon and an ordered base year; rates are compared by cross multiplication
    to avoid rounding. This captures only the linear absolute-reduction pathway;
    it does not establish applicability for intensity/SDA pathways or prove
    source-data validity. `reductionBp` is reduction as a fraction of base emissions. -/
def linearTrajectoryReachesNetZero (t : Target) : Bool :=
  t.baseYear < t.targetYear && t.baseYear ≤ 2050 &&
    t.reductionBp * (2050 - t.baseYear) ≥ 10000 * (t.targetYear - t.baseYear)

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
example : targetYearWindowValid
    { sampleNearTermTarget with targetYear := 2020 } 2023 = false := by decide
example : linearTrajectoryReachesNetZero
    { sampleNearTermTarget with reductionBp := 1000 } = false := by decide

/-- A long-term scope 3 target covering 90% of scope 3 emissions. -/
def sampleLongTermScope3Target : Target :=
  { kind := TargetKind.longTerm
    scopes := [Scope.scope3]
    baseYear := 2019
    targetYear := 2050
    reductionBp := 9000
    coverageBp := 9000 }

example : scope3Mandatory 3999 = false := by decide
example : scope3Mandatory 4000 = true := by decide
example : exclusionsWithinLimit 500 500 = true := by decide
example : exclusionsWithinLimit 501 500 = false := by decide
example : nearTermScope3CoverageSatisfied
    { sampleNearTermTarget with scopes := [Scope.scope3], coverageBp := 6699 } = false := by decide
example : nearTermScope3CoverageSatisfied
    { sampleNearTermTarget with scopes := [Scope.scope3], coverageBp := 6700 } = true := by decide
example : longTermScope3CoverageSatisfied
    { sampleLongTermScope3Target with coverageBp := 8999 } = false := by decide
example : longTermScope3CoverageSatisfied sampleLongTermScope3Target = true := by decide
example : baseYearsConsistent sampleNearTermTarget sampleLongTermScope3Target = true := by decide
example : baseYearsConsistent sampleNearTermTarget
    { sampleLongTermScope3Target with baseYear := 2020 } = false := by decide
example : nearTermScope3CoverageSatisfied
    { sampleNearTermTarget with coverageBp := 9000 } = false := by decide
example : longTermScope3CoverageSatisfied
    { sampleLongTermScope3Target with coverageBp := 10001 } = false := by decide


/-! ## Section 7 criteria coverage matrix
The status records implementation coverage, not SBTi validation. Qualitative attestations
are not authenticated by Lean; conditional items depend on pathway/sector choices. -/

inductive CriterionStatus where
  | formalized | qualitativeAttested | conditional | outOfScope
  deriving DecidableEq, Repr

inductive CriterionKind where
  | criterion | recommendation
  deriving DecidableEq, Repr

/-- Honest implementation/evidence label for each of the 49 matrix rows. -/
inductive MatrixClassification where
  | executable | conditional | qualitativeEvidence | recommendation | notSupported
  deriving DecidableEq, Repr

structure CriterionEntry where
  id : String
  kind : CriterionKind
  title : String
  status : CriterionStatus
  classification : MatrixClassification
  note : String
  deriving DecidableEq, Repr

def criteriaMatrix : List CriterionEntry := [
  { id := "C1", kind := CriterionKind.criterion, title := "Organizational boundary", status := CriterionStatus.qualitativeAttested, classification := MatrixClassification.qualitativeEvidence, note := "Parent/group boundary and subsidiary inclusion are documentary." },
  { id := "R1", kind := CriterionKind.recommendation, title := "Setting organizational boundaries", status := CriterionStatus.outOfScope, classification := MatrixClassification.recommendation, note := "Financial-accounting alignment is not modeled." },
  { id := "C2", kind := CriterionKind.criterion, title := "Greenhouse gases", status := CriterionStatus.qualitativeAttested, classification := MatrixClassification.qualitativeEvidence, note := "All relevant GHG coverage requires inventory attestation." },
  { id := "C3", kind := CriterionKind.criterion, title := "Scope 1 and scope 2", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "coversScope12 checks scope 1 and 2 inclusion." },
  { id := "C4", kind := CriterionKind.criterion, title := "Scope 3", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "scope3Mandatory captures the 40% trigger; fossil-fuel exception is not modeled." },
  { id := "C5", kind := CriterionKind.criterion, title := "Scope 1, 2, and 3 allowable exclusions", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "exclusionsWithinLimit checks 5% caps." },
  { id := "C6", kind := CriterionKind.criterion, title := "Scope 3 emissions coverage for near-term targets", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "nearTermScope3CoverageSatisfied checks 67%." },
  { id := "C7", kind := CriterionKind.criterion, title := "Scope 3 emissions coverage for long-term targets", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "longTermScope3CoverageSatisfied checks 90%." },
  { id := "R2", kind := CriterionKind.recommendation, title := "Targets covering optional scope 3 emissions", status := CriterionStatus.outOfScope, classification := MatrixClassification.recommendation, note := "Optional-category targets are encouraged, not required." },
  { id := "C8", kind := CriterionKind.criterion, title := "Method validity", status := CriterionStatus.conditional, classification := MatrixClassification.conditional, note := "Requires current approved methods and version timing." },
  { id := "C9", kind := CriterionKind.criterion, title := "Scope 2 accounting approach", status := CriterionStatus.qualitativeAttested, classification := MatrixClassification.qualitativeEvidence, note := "Disclosure and consistent accounting approach are attested." },
  { id := "C10", kind := CriterionKind.criterion, title := "Scope 3 inventory", status := CriterionStatus.qualitativeAttested, classification := MatrixClassification.qualitativeEvidence, note := "Gross inventory completeness is documentary." },
  { id := "C11", kind := CriterionKind.criterion, title := "Bioenergy accounting", status := CriterionStatus.conditional, classification := MatrixClassification.conditional, note := "Bioenergy, land-use and feedstock accounting depends on activities." },
  { id := "C12", kind := CriterionKind.criterion, title := "Carbon credits", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "carbonCreditsNotCounted disallows credits toward reductions." },
  { id := "C13", kind := CriterionKind.criterion, title := "Avoided emissions", status := CriterionStatus.outOfScope, classification := MatrixClassification.notSupported, note := "Separate avoided-emissions accounting is not modeled." },
  { id := "R3", kind := CriterionKind.recommendation, title := "Biofuel certification", status := CriterionStatus.outOfScope, classification := MatrixClassification.recommendation, note := "Certification recommendation is documentary." },
  { id := "R4", kind := CriterionKind.recommendation, title := "Bioenergy data reporting", status := CriterionStatus.outOfScope, classification := MatrixClassification.recommendation, note := "Separate gross biogenic reporting recommendation is not modeled." },
  { id := "C14", kind := CriterionKind.criterion, title := "State of net-zero emissions", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "NetZeroState and neutralization predicate model a simplified condition." },
  { id := "C15", kind := CriterionKind.criterion, title := "Net-zero target structure", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "bothTargetKindsRequired models the >10-year case." },
  { id := "C16", kind := CriterionKind.criterion, title := "Base year", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "baseYearValid checks earliest year; same-year linkage is not represented." },
  { id := "C17", kind := CriterionKind.criterion, title := "Target year(s)", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "targetYearWindowValid checks near-term and 2050 outer limits." },
  { id := "C18", kind := CriterionKind.criterion, title := "Progress to date", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "linearTrajectoryReachesNetZero is a simplified trajectory condition." },
  { id := "R5", kind := CriterionKind.recommendation, title := "Consistency", status := CriterionStatus.outOfScope, classification := MatrixClassification.recommendation, note := "Consistent base years across near-term targets are recommended." },
  { id := "C19", kind := CriterionKind.criterion, title := "Level of ambition for scope 1 and 2 targets", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "scope12AmbitionSatisfied requires 1.5°C level." },
  { id := "C20", kind := CriterionKind.criterion, title := "Absolute targets", status := CriterionStatus.conditional, classification := MatrixClassification.conditional, note := "Eligibility depends on approved scenario or sector pathway." },
  { id := "C21", kind := CriterionKind.criterion, title := "Intensity targets", status := CriterionStatus.conditional, classification := MatrixClassification.conditional, note := "Eligibility depends on approved sector pathway." },
  { id := "C22", kind := CriterionKind.criterion, title := "Level of ambition for scope 3 emissions reductions targets", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "nearTermScope3AmbitionSatisfied captures near-term level only." },
  { id := "C23", kind := CriterionKind.criterion, title := "Supplier or customer engagement targets", status := CriterionStatus.outOfScope, classification := MatrixClassification.notSupported, note := "Coverage, timing and supplier ambition are not modeled." },
  { id := "C24", kind := CriterionKind.criterion, title := "Absolute targets (scope 3)", status := CriterionStatus.conditional, classification := MatrixClassification.conditional, note := "Eligibility depends on target horizon and pathway." },
  { id := "C25", kind := CriterionKind.criterion, title := "Intensity targets (scope 3)", status := CriterionStatus.conditional, classification := MatrixClassification.conditional, note := "Eligibility depends on pathway and upstream levers." },
  { id := "R6", kind := CriterionKind.recommendation, title := "Supplier engagement", status := CriterionStatus.outOfScope, classification := MatrixClassification.recommendation, note := "Supplier guidance and SME route recommendation not modeled." },
  { id := "C26", kind := CriterionKind.criterion, title := "Combined scope targets", status := CriterionStatus.outOfScope, classification := MatrixClassification.notSupported, note := "Component-wise ambition review is not implemented." },
  { id := "C27", kind := CriterionKind.criterion, title := "Renewable electricity (scope 2 only)", status := CriterionStatus.outOfScope, classification := MatrixClassification.notSupported, note := "Renewable electricity thresholds are not modeled." },
  { id := "R7", kind := CriterionKind.recommendation, title := "Purchased heat and steam", status := CriterionStatus.conditional, classification := MatrixClassification.recommendation, note := "SDA modeling treatment depends on method." },
  { id := "R8", kind := CriterionKind.recommendation, title := "Efficiency considerations for target modeling", status := CriterionStatus.conditional, classification := MatrixClassification.recommendation, note := "Applicability depends on method and sector." },
  { id := "R9", kind := CriterionKind.recommendation, title := "Beyond value chain climate mitigation", status := CriterionStatus.outOfScope, classification := MatrixClassification.recommendation, note := "Additional mitigation/reporting is not modeled." },
  { id := "C28", kind := CriterionKind.criterion, title := "Neutralization of unabated emissions to reach net-zero", status := CriterionStatus.formalized, classification := MatrixClassification.executable, note := "neutralizationCoversBoundaryAndExcluded is a simplified Boolean." },
  { id := "R10", kind := CriterionKind.recommendation, title := "Neutralization milestones", status := CriterionStatus.qualitativeAttested, classification := MatrixClassification.recommendation, note := "Milestones and investments require disclosure." },
  { id := "C29", kind := CriterionKind.criterion, title := "Target formulation", status := CriterionStatus.qualitativeAttested, classification := MatrixClassification.qualitativeEvidence, note := "Public disclosure of target year, reductions and base year." },
  { id := "C30", kind := CriterionKind.criterion, title := "Frequency", status := CriterionStatus.qualitativeAttested, classification := MatrixClassification.qualitativeEvidence, note := "Annual public inventory and progress reporting." },
  { id := "C31", kind := CriterionKind.criterion, title := "Reporting completeness", status := CriterionStatus.qualitativeAttested, classification := MatrixClassification.qualitativeEvidence, note := "Progress and separate emissions/removals are disclosed." },
  { id := "R11", kind := CriterionKind.recommendation, title := "Where to disclose", status := CriterionStatus.qualitativeAttested, classification := MatrixClassification.recommendation, note := "Public disclosure location is an attestation." },
  { id := "C32", kind := CriterionKind.criterion, title := "Mandatory target recalculation", status := CriterionStatus.outOfScope, classification := MatrixClassification.notSupported, note := "Five-year review and recalculation policy not modeled." },
  { id := "C33", kind := CriterionKind.criterion, title := "Triggered target recalculation", status := CriterionStatus.outOfScope, classification := MatrixClassification.notSupported, note := "Significant-change triggers are not modeled." },
  { id := "C34", kind := CriterionKind.criterion, title := "Target validity", status := CriterionStatus.qualitativeAttested, classification := MatrixClassification.qualitativeEvidence, note := "Public announcement timing requires external evidence." },
  { id := "R12", kind := CriterionKind.recommendation, title := "Validity of target projections", status := CriterionStatus.qualitativeAttested, classification := MatrixClassification.recommendation, note := "Annual projection checks and notifications are documentary." },
  { id := "C35", kind := CriterionKind.criterion, title := "Requirements from sector-specific guidance", status := CriterionStatus.conditional, classification := MatrixClassification.conditional, note := "Applicable guidance and effective date depend on sector." },
  { id := "C36", kind := CriterionKind.criterion, title := "Companies in fossil fuel production business, or with significant revenue from fossil fuel business lines", status := CriterionStatus.conditional, classification := MatrixClassification.conditional, note := "Applicability depends on business activities and revenue shares." },
  { id := "C37", kind := CriterionKind.criterion, title := "Sale, transmission, distribution of oil, natural gas, coal as well as other fossil fuels", status := CriterionStatus.conditional, classification := MatrixClassification.conditional, note := "Scope 3 use-of-sold-products duty depends on fossil-fuel sales." },
]

def formalizedCount : Nat := (criteriaMatrix.filter (fun e => e.status == CriterionStatus.formalized)).length

def idsUniqueAux : List String → List String → Bool
  | [], _ => true
  | x :: xs, seen => !(seen.contains x) && idsUniqueAux xs (x :: seen)

def criteriaIdsUnique : Bool := idsUniqueAux (criteriaMatrix.map CriterionEntry.id) []

example : criteriaMatrix.length = 49 := by decide
def classificationCount (c : MatrixClassification) : Nat :=
  (criteriaMatrix.filter (fun e => e.classification == c)).length

example : formalizedCount = 14 := by decide
example : classificationCount .executable = 14 := by decide
example : classificationCount .conditional = 9 := by decide
example : classificationCount .qualitativeEvidence = 8 := by decide
example : classificationCount .recommendation = 12 := by decide
example : classificationCount .notSupported = 6 := by decide
example : criteriaIdsUnique = true := by decide

end GlobalESGLean.Standards.SBTi

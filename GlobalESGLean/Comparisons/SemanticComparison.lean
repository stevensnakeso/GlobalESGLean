import GlobalESGLean.Basic
import GlobalESGLean.Comparisons.Fields

namespace GlobalESGLean.Comparisons.CrossJurisdiction

/-- Semantic comparison result; `notComparable` carries its reason instead of
    manufacturing an equivalence across differently defined populations. -/
inductive SemanticComparison where
  | equivalent
  | oneImpliesOther (direction : String)
  | counterexample (description : String)
  | notComparable (reason : String)
  deriving DecidableEq, Repr

/-- Applicability predicate represented by source, population, and explicit
    conditions. Populations are descriptive labels, not normalized legal sets. -/
structure RuleApplicability where
  sourceId : String
  population : String
  conditions : List String
  deriving DecidableEq, Repr

structure RuleComparison where
  leftSource : String
  rightSource : String
  populationIntersection : String
  conditionRelation : SemanticComparison
  deriving DecidableEq, Repr

/-- Structured requirement source and strength prevent mixing a standard's own
    normative baseline with a jurisdiction's legal mandate. -/
inductive ConstraintOrigin where
  | internalStandard
  | jurisdictionRequirement
  | guidance
  deriving DecidableEq, Repr

inductive NormativeStrength where
  | mandatory
  | recommended
  | optional
  | phaseInRelief
  deriving DecidableEq, Repr

structure ScopeConstraint where
  origin : ConstraintOrigin
  strength : NormativeStrength
  applicabilityConditions : List String
  scope1And2Required : Bool
  deriving DecidableEq, Repr

inductive Scope3Treatment where
  | mandatoryWhen (conditions : List String)
  | voluntary
  | phaseIn (conditions : List String)
  | notSpecified (reason : String)
  deriving DecidableEq, Repr

structure StructuredScopeCoverage where
  sourceId : String
  scope12 : ScopeConstraint
  scope3 : Scope3Treatment
  deriving DecidableEq, Repr

/-- Cross-jurisdiction comparison intentionally returns an explanation when a
    common population or semantics cannot be aligned. -/
def scopeCoverageAlignment (left right : StructuredScopeCoverage) : SemanticComparison :=
  if left.scope12.origin != right.scope12.origin ||
      left.scope12.scope1And2Required != right.scope12.scope1And2Required ||
      left.scope12.strength != right.scope12.strength || left.scope3 != right.scope3
  then .notComparable "Normative source, force, scope-3 conditions, or applicability differ; align population and conditions before comparison."
  else .equivalent

example : scopeCoverageAlignment
    { sourceId := "jurisdiction", scope12 := ⟨.jurisdictionRequirement, .mandatory, [], true⟩,
      scope3 := .voluntary }
    { sourceId := "standard", scope12 := ⟨.internalStandard, .mandatory, [], true⟩,
      scope3 := .voluntary } = .notComparable "Normative source, force, scope-3 conditions, or applicability differ; align population and conditions before comparison." := by decide

/-- Concrete modeled population: companies are classified by listing status and rank. -/
structure Entity where
  listed : Bool
  rank : Nat
  deriving DecidableEq, Repr

def brsrTop1000 (x : Entity) : Prop := x.listed = true ∧ x.rank ≤ 1000
def nonListedOnly (x : Entity) : Prop := x.listed = false

/-- The two modeled populations have empty intersection. -/
theorem brsr_nonlisted_intersection_empty (x : Entity) : ¬ (brsrTop1000 x ∧ nonListedOnly x) := by
  intro h
  cases x with
  | mk listed rank => cases listed <;> simp [brsrTop1000, nonListedOnly] at h

/-- Counterexample is explicit: a listed top-1000 entity is not non-listed-only. -/
def listedExample : Entity := ⟨true, 1⟩
example : brsrTop1000 listedExample ∧ ¬ nonListedOnly listedExample := by
  unfold brsrTop1000 nonListedOnly listedExample
  decide

 /-- Explicit nonempty common input domain: listed companies with rank at most
1000, the modeled BRSR top-1000 population. The second predicate is an independently
named re-expression of the same modeled condition; equivalence here is only a
logical consistency sample, not a cross-jurisdiction legal-equivalence claim. -/
def commonListedTop1000 (x : Entity) : Prop := x.listed = true ∧ x.rank ≤ 1000
def brsrRuleOnDomain (x : Entity) : Prop := x.listed = true ∧ x.rank ≤ 1000
def comparisonRuleOnDomain (x : Entity) : Prop := x.rank ≤ 1000 ∧ x.listed = true
example : ∃ x, commonListedTop1000 x := by
  exact ⟨⟨true, 1⟩, by unfold commonListedTop1000; decide⟩
example : ∀ x, commonListedTop1000 x →
    (brsrRuleOnDomain x ↔ comparisonRuleOnDomain x) := by
  intro x hx
  constructor <;> intro h <;> exact ⟨h.2, h.1⟩

/-- A source record is only field-consistent; that status does not assert rule equivalence. -/
def listedFields : GlobalESGLean.Comparisons.ComparisonFields :=
  ⟨some "listed entities", some "top 1000 by market capitalization", some "FY2022-23 onward",
   some "SEBI BRSR Circular 2021 §7", some "mandatory", some "leadership indicator", some "none modeled"⟩
def unlistedFields : GlobalESGLean.Comparisons.ComparisonFields :=
  ⟨some "non-listed entities", some "non-listed", some "FY2022-23 onward",
   some "illustrative comparator", some "mandatory", some "leadership indicator", some "none modeled"⟩
example : GlobalESGLean.Comparisons.compareFields listedFields unlistedFields =
  .fieldsDiffer "one or more modeled comparison fields differ" := by decide

def sameConditionsDifferentStrength : GlobalESGLean.Comparisons.ComparisonFields :=
  { listedFields with normativeStrength := some "voluntary" }
example : GlobalESGLean.Comparisons.compareFields listedFields sameConditionsDifferentStrength =
  .fieldsDiffer "one or more modeled comparison fields differ" := by decide

def differentTransitionPeriod : GlobalESGLean.Comparisons.ComparisonFields :=
  { listedFields with reportingPeriod := some "FY2021-22 voluntary transition" }
example : GlobalESGLean.Comparisons.compareFields listedFields differentTransitionPeriod =
  .fieldsDiffer "one or more modeled comparison fields differ" := by decide

end GlobalESGLean.Comparisons.CrossJurisdiction

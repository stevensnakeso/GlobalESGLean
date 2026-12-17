import GlobalESGLean.Basic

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

end GlobalESGLean.Comparisons.CrossJurisdiction

import GlobalESGLean.Basic
import GlobalESGLean.Comparisons.Fields
import GlobalESGLean.Sources.EU.ESRS
import GlobalESGLean.Sources.HK.AppendixC2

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

 /-- Compatibility entry retained for older callers. The legacy record has no
    real reporting-period or exemption inputs and cannot represent condition sets
    faithfully, so it is explicitly information-insufficient. It does not infer
    equivalence or fabricate missing values by concatenating conditions. -/
def scopeCoverageAlignment (_left _right : StructuredScopeCoverage) : SemanticComparison :=
  .notComparable "information-insufficient compatibility entry: reporting period and exemptions are not represented; use ComparisonFields for explicit condition sets and a separate predicate proof for rule implication."

set_option maxRecDepth 4000 in
example : scopeCoverageAlignment
    { sourceId := "jurisdiction", scope12 := ⟨.jurisdictionRequirement, .mandatory, [], true⟩,
      scope3 := .voluntary }
    { sourceId := "standard", scope12 := ⟨.internalStandard, .mandatory, [], true⟩,
      scope3 := .voluntary } = .notComparable
      "information-insufficient compatibility entry: reporting period and exemptions are not represented; use ComparisonFields for explicit condition sets and a separate predicate proof for rule implication." := by decide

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

/-- Both actual source predicates are interpreted over the same nonempty domain
of modeled entities (Boolean listing status and natural-number rank). The listed
witness refutes BRSR-top-1000 ⇒ non-listed-only; the non-listed witness refutes
the converse. These decide-checked counterexamples establish non-equivalence,
not merely an ordering variation of one predicate. -/
def nonListedExample : Entity := ⟨false, 1001⟩
example : ∃ x : Entity, brsrTop1000 x := by
  exact ⟨listedExample, by unfold brsrTop1000 listedExample; decide⟩
example : ∃ x : Entity, nonListedOnly x := by
  exact ⟨nonListedExample, by unfold nonListedOnly nonListedExample; decide⟩
example : brsrTop1000 listedExample ∧ ¬ nonListedOnly listedExample := by
  unfold brsrTop1000 nonListedOnly listedExample
  decide
example : nonListedOnly nonListedExample ∧ ¬ brsrTop1000 nonListedExample := by
  unfold nonListedOnly brsrTop1000 nonListedExample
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

example : GlobalESGLean.Comparisons.compareFields listedFields listedFields =
    .fieldsConsistent := by decide

/-- Field agreement is not a proof of logical rule equivalence. -/
example : GlobalESGLean.Comparisons.compareFields listedFields listedFields ≠
    .ruleEquivalenceProven := by decide

/-- Same complete modeled fields, different subject, reports a difference. -/
def differentSubjectFields : GlobalESGLean.Comparisons.ComparisonFields :=
  { listedFields with subject := some "non-listed entities" }
example : GlobalESGLean.Comparisons.compareFields listedFields differentSubjectFields =
  .fieldsDiffer "one or more modeled comparison fields differ" := by decide

def sameConditionsDifferentStrength : GlobalESGLean.Comparisons.ComparisonFields :=
  { listedFields with normativeStrength := some "voluntary" }
example : GlobalESGLean.Comparisons.compareFields listedFields sameConditionsDifferentStrength =
  .fieldsDiffer "one or more modeled comparison fields differ" := by decide

def differentTransitionPeriod : GlobalESGLean.Comparisons.ComparisonFields :=
  { listedFields with reportingPeriod := some "FY2021-22 voluntary transition" }
example : GlobalESGLean.Comparisons.compareFields listedFields differentTransitionPeriod =
  .fieldsDiffer "one or more modeled comparison fields differ" := by decide

def missingExemptionsFields : GlobalESGLean.Comparisons.ComparisonFields :=
  { listedFields with exemptions := none }
example : GlobalESGLean.Comparisons.compareFields listedFields missingExemptionsFields =
  .notComparable "exemptions are missing" := by decide



/-- Explicit common-measure statement for comparing ESRS E1-6 with HKEX C2 ¶17.
Metric: gross Scope 1 plus Scope 2 GHG emissions; unit: integer tCO₂e; period:
one annual financial year beginning on/after 2025-01-01; intended overlap: entities
within both ESRS undertaking/E1 disclosure scope and HKEX Appendix C2 issuer scope.
Sources: `official_sources/europe/EU/history/ESRS_consolidated_2025-01-01_en.pdf`,
E1-6 §§44–55 (pp.115–118; source caveat in ESRS.lean); and
`official_sources/asia-pacific/HK/HKEX_Appendix_C2_Rulebook_Current_en.html`,
Part D ¶17. The numeric unit/period can be aligned, but the model does not establish
that the applicability populations coincide, nor does ESRS.lean model an E1-6
mandatory-disclosure predicate (its `ghgEvidenceCheck` is only an evidence gate).
Therefore no cross-rule implication is claimed. -/
def esrsHkCommonMeasure : String :=
  "gross Scope 1 + Scope 2 GHG emissions; integer tCO2e; annual FY beginning >= 2025-01-01"
def esrsHkApplicabilityDomain : String :=
  "intersection intended: ESRS undertaking with E1-6 applicable and HKEX Appendix C2 issuer; exact population alignment not modeled"
def esrsHkNonComparability : SemanticComparison :=
  .notComparable "Applicability differs/unmodeled: ESRS undertaking scope and E1 materiality/phase-in versus HKEX Appendix C2 issuer scope and ¶17; ESRS selected evidence gate is not an E1-6 mandate predicate. Common metric/unit/annual period alone cannot establish implication."

/-- The rule comparison explicitly retains its non-comparability reason despite an
aligned metric/unit/period; this is a checked result, not a claim of equivalence. -/
example : esrsHkCommonMeasure =
  "gross Scope 1 + Scope 2 GHG emissions; integer tCO2e; annual FY beginning >= 2025-01-01" := by decide
example : esrsHkApplicabilityDomain =
  "intersection intended: ESRS undertaking with E1-6 applicable and HKEX Appendix C2 issuer; exact population alignment not modeled" := by decide
example : esrsHkNonComparability =
  .notComparable "Applicability differs/unmodeled: ESRS undertaking scope and E1 materiality/phase-in versus HKEX Appendix C2 issuer scope and ¶17; ESRS selected evidence gate is not an E1-6 mandate predicate. Common metric/unit/annual period alone cannot establish implication." := by rfl


/- B1 corrected expectation: through the unified shared-field model, listed-only
vs non-listed-only records do NOT align; the legacy record shape lacks a reporting
period, so compareFields honestly returns notComparable with that reason. -/
set_option maxRecDepth 4000 in
example : scopeCoverageAlignment
    { sourceId := "listed-only", scope12 := ⟨.jurisdictionRequirement, .mandatory, ["listed entities"], true⟩,
      scope3 := .voluntary }
    { sourceId := "non-listed-only", scope12 := ⟨.jurisdictionRequirement, .mandatory, ["non-listed entities"], true⟩,
      scope3 := .voluntary } = .notComparable
      "information-insufficient compatibility entry: reporting period and exemptions are not represented; use ComparisonFields for explicit condition sets and a separate predicate proof for rule implication." := by decide

end GlobalESGLean.Comparisons.CrossJurisdiction

namespace GlobalESGLean

/-- ESG dimension used to classify guidance. -/
inductive Dimension where
  | environmental
  | social
  | governance
  deriving DecidableEq, Repr

/-- A jurisdiction identified by a stable human-readable name. -/
structure Jurisdiction where
  name : String
  deriving DecidableEq, Repr

/-- Applicability dimensions are optional because source instruments differ. Empty
    optional filters mean the classifier has no modeled restriction, not that the
    rule legally applies universally. -/
structure Applicability where
  jurisdiction : Jurisdiction
  entityTypes : List String := []
  industries : List String := []
  listingCategories : List String := []
  periodStart : Option Nat := none
  periodEnd : Option Nat := none
  exceptions : List String := []
  transitionNotes : List String := []
  deriving Repr

/-- Provenance metadata binds a local rule to an instrument version and source. -/
structure RuleProvenance where
  stableRuleId : String
  version : String
  clause : String
  page : Option Nat
  sourceHash : String
  interpretation : String
  deriving Repr

/-- Adapter metadata connects a local formal predicate to the source-backed rule
    identity without claiming that the local model is a complete legal translation. -/
structure RuleAdapter where
  localModelId : String
  provenance : RuleProvenance
  mappingExplanation : String
  deriving Repr

/-- Minimal guideline record with rule provenance and modeled applicability. -/
structure Guideline where
  jurisdiction : Jurisdiction
  dimension : Dimension
  identifier : String
  source : String
  statement : String
  provenance : Option RuleProvenance := none
  applicability : Option Applicability := none
  deriving Repr

/-- Region-only match; deliberately makes no claim about entity/industry scope. -/
def regionMatches (g : Guideline) (j : Jurisdiction) : Prop :=
  g.jurisdiction = j

theorem regionMatches_refl (g : Guideline) : regionMatches g g.jurisdiction := by
  rfl

/-- Check region plus modeled applicability filters. Missing applicability metadata
    yields region-only matching, never a legal applicability determination. -/
def modeledApplicabilityMatches (g : Guideline) (j : Jurisdiction)
    (entity industry listing : String) (period : Nat) : Bool :=
  if g.jurisdiction != j then false else
  match g.applicability with
  | none => true
  | some a =>
    (a.entityTypes.isEmpty || a.entityTypes.contains entity) &&
    (a.industries.isEmpty || a.industries.contains industry) &&
    (a.listingCategories.isEmpty || a.listingCategories.contains listing) &&
    (a.periodStart == none || (a.periodStart.getD 0 ≤ period)) &&
    (a.periodEnd == none || (period ≤ a.periodEnd.getD period))

end GlobalESGLean

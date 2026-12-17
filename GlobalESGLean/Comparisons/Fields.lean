import GlobalESGLean.Basic

namespace GlobalESGLean.Comparisons

/-- Shared, conservative schema for comparing modeled source rules. `None` means
that the source record does not establish the field; it is not a wildcard. -/
structure ComparisonFields where
  subject : Option String
  applicability : Option String
  reportingPeriod : Option String
  source : Option String
  normativeStrength : Option String
  scope3Trigger : Option String
  exemptions : Option String
  deriving DecidableEq, Repr

inductive FieldVerdict where
  | fieldsConsistent
  | ruleEquivalenceProven
  | notComparable (reason : String)
  | fieldsDiffer (reason : String)
  deriving DecidableEq, Repr

/-- Missing or misaligned inputs produce a concrete limitation, never equivalence. -/
def compareFields (a b : ComparisonFields) : FieldVerdict :=
  if a.subject.isNone || b.subject.isNone then .notComparable "subject/entity is not modeled"
  else if a.applicability.isNone || b.applicability.isNone then .notComparable "applicability conditions are missing"
  else if a.reportingPeriod.isNone || b.reportingPeriod.isNone then .notComparable "reporting period is missing"
  else if a.source.isNone || b.source.isNone then .notComparable "source provenance is missing"
  else if a.normativeStrength.isNone || b.normativeStrength.isNone then .notComparable "normative strength is missing"
  else if a.scope3Trigger.isNone || b.scope3Trigger.isNone then .notComparable "Scope 3 trigger is missing"
  else if a.exemptions.isNone || b.exemptions.isNone then .notComparable "exemptions are missing"
  else if a != b then .fieldsDiffer "one or more modeled comparison fields differ"
  else .fieldsConsistent

end GlobalESGLean.Comparisons

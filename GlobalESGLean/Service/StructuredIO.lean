import GlobalESGLean.Basic

/-!
# Structured boundary for external callers

This is a bounded, dependency-free transport schema, not a parser, legal opinion,
or a replacement for the selected standard-specific predicates. Callers must map
external values into the typed record and retain source provenance themselves.
-/
namespace GlobalESGLean.Service.StructuredIO

/-- Supported, explicit physical units. No implicit unit conversion is performed. -/
inductive Unit where
  | tCO2e | kgCO2e | currencyUnit | employeeCount
  deriving DecidableEq, Repr

/-- An optional numeric observation; `none` is missing, never silently zero. -/
structure Measurement where
  value : Option Nat
  unit : Unit
  deriving DecidableEq, Repr

/-- Bounded external request. Version identifies the caller's chosen rule set. -/
structure Request where
  schemaVersion : Nat
  ruleSetVersion : Nat
  ruleId : String
  jurisdiction : String
  subjectId : String
  measurement : Measurement
  evidenceReference : String
  deriving DecidableEq, Repr

inductive Conclusion where
  | readyForRuleEvaluation | incomplete | rejected
  deriving DecidableEq, Repr

/-- Validation problems are explicit and machine-readable. -/
inductive ValidationIssue where
  | unsupportedSchemaVersion | unsupportedRuleSetVersion
  | missingRuleId | missingJurisdiction | missingSubject
  | missingValue | missingEvidence
  deriving DecidableEq, Repr

/-- Structured response includes traceable evidence and explicit human work items. -/
structure Response where
  ruleId : String
  conclusion : Conclusion
  issues : List ValidationIssue
  evidence : List String
  humanTodos : List String
  deriving DecidableEq, Repr

/-- Accepted schema and rule set versions in this initial, illustrative contract. -/
def supportedSchemaVersion : Nat := 1
def supportedRuleSetVersion : Nat := 1

/-- Validate transport completeness without inferring a substantive compliance result.
Units are mandatory by construction; rule-specific expected units remain a caller
or adapter obligation and should be checked before invoking this boundary. -/
def validate (r : Request) : Response := Id.run do
  let mut issues : List ValidationIssue := []
  if r.schemaVersion != supportedSchemaVersion then
    issues := issues ++ [.unsupportedSchemaVersion]
  if r.ruleSetVersion != supportedRuleSetVersion then
    issues := issues ++ [.unsupportedRuleSetVersion]
  if r.ruleId.isEmpty then issues := issues ++ [.missingRuleId]
  if r.jurisdiction.isEmpty then issues := issues ++ [.missingJurisdiction]
  if r.subjectId.isEmpty then issues := issues ++ [.missingSubject]
  if r.measurement.value.isNone then issues := issues ++ [.missingValue]
  if r.evidenceReference.isEmpty then issues := issues ++ [.missingEvidence]
  let conclusion := if issues.isEmpty then .readyForRuleEvaluation else .incomplete
  let todos := if issues.isEmpty then
      ["Run the selected, version-matched substantive rule; human-review the source evidence."]
    else ["Resolve each validation issue; confirm unit compatibility and applicable period."]
  let evidence := if r.evidenceReference.isEmpty then [] else [r.evidenceReference]
  return ({ ruleId := r.ruleId, conclusion := conclusion, issues := issues, evidence := evidence, humanTodos := todos } : Response)

/-- A missing value is surfaced as incomplete rather than treated as zero. -/
def missingValueExample : Response := validate
  { schemaVersion := 1, ruleSetVersion := 1, ruleId := "GHG-S1", jurisdiction := "global",
    subjectId := "example", measurement := ⟨none, .tCO2e⟩, evidenceReference := "source#p.1" }
example : missingValueExample.conclusion = .incomplete := by rfl
example : missingValueExample.issues = [.missingValue] := by rfl

end GlobalESGLean.Service.StructuredIO

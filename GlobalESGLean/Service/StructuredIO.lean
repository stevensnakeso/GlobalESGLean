import GlobalESGLean.Basic
import GlobalESGLean.Assessment.Verdict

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

/-! India BRSR-specific typed validation/evaluation adapter. Kept additive so the
original transport contract remains source-compatible. Strings here are external
claims; the model does not authenticate documents or legal applicability. -/


/-! India BRSR-specific typed validation/evaluation adapter. Strings and applicability
claims are external assertions; this model does not authenticate them. -/
namespace IndiaBRSR
open GlobalESGLean.Assessment

inductive MetricUnit where
  | tCO2e | kgCO2e | INR | INRCrore
  deriving DecidableEq, Repr

structure Input where
  schemaVersion : Nat
  ruleId : String
  ruleVersion : String
  subject : String
  industry : String
  listingCategory : String
  fiscalYear : Nat
  metric : String
  value : Option Nat
  unit : MetricUnit
  evidence : String
  applicabilitySource : String
  deriving Repr

inductive Issue where
  | schemaVersion | ruleVersion | missingRule | unknownRule | missingSubject
  | missingEvidence | missingValue | wrongMetric | incompatibleUnit
  deriving DecidableEq, Repr

structure Outcome where
  ruleId : String
  version : String
  provision : String
  sourceSummary : String
  verdict : RuleVerdict
  issues : List Issue
  evidence : List String
  humanTodos : List String
  deriving Repr

def ruleId : String := "IN-SEBI-BRSR-CORE-ENERGY-01"
def ruleVersion : String := "2023"
def provision : String := "BRSR Core: renewable energy within total energy (bounded screen)"

def isSpace (c : Char) : Bool := c == ' ' || c == '\t' || c == '\n' || c == '\r'
def trimLeft : List Char → List Char
  | c :: cs => if isSpace c then trimLeft cs else c :: cs
  | [] => []
def trim (s : String) : String :=
  List.asString (trimLeft ((trimLeft s.toList.reverse).reverse))

def applicable (i : Input) : Bool := trim i.listingCategory == "top-1000" &&
  trim i.industry != "excluded" && 2024 ≤ i.fiscalYear && i.fiscalYear ≤ 2026 &&
  !(trim i.applicabilitySource).isEmpty

def evaluate (i : Input) : Outcome := Id.run do
  let mut issues : List Issue := []
  if i.schemaVersion != 1 then issues := issues ++ [.schemaVersion]
  if trim i.ruleVersion != ruleVersion then issues := issues ++ [.ruleVersion]
  if (trim i.ruleId).isEmpty then issues := issues ++ [.missingRule]
  else if trim i.ruleId != ruleId then issues := issues ++ [.unknownRule]
  if (trim i.subject).isEmpty then issues := issues ++ [.missingSubject]
  if (trim i.evidence).isEmpty then issues := issues ++ [.missingEvidence]
  if i.value.isNone then issues := issues ++ [.missingValue]
  if trim i.metric != "renewable-energy" then issues := issues ++ [.wrongMetric]
  if i.unit != .tCO2e then issues := issues ++ [.incompatibleUnit]
  let state := if !issues.isEmpty then VerdictState.insufficientEvidence
    else if !applicable i then VerdictState.notApplicable
    else VerdictState.passed
  let reason := if !issues.isEmpty then "Rejected/incomplete input; inspect explicit field issues."
    else if !applicable i then "Outside bounded top-1000, industry, FY2024-26 rule scope; assertion source retained."
    else "Required disclosure evidence and compatible tCO2e value supplied; zero is a genuine reported value. This screen does not establish target achievement."
  let v : RuleVerdict := { ruleId := ruleId, state := state, origin := (if state == VerdictState.passed then ConclusionOrigin.computed else ConclusionOrigin.humanDeclared), reason := reason }
  return { ruleId := ruleId, version := ruleVersion, provision := provision, sourceSummary := "SEBI BRSR Core 2023; bounded local screen; applicability source: " ++ trim i.applicabilitySource, verdict := v, issues := issues, evidence := if (trim i.evidence).isEmpty then [] else [trim i.evidence], humanTodos := ["Human-review source document, reporting boundary, and operative SEBI applicability; confirm rule interpretation."] }

def sample : Input := { schemaVersion := 1, ruleId := ruleId, ruleVersion := ruleVersion, subject := "Example issuer", industry := "manufacturing", listingCategory := "top-1000", fiscalYear := 2024, metric := "renewable-energy", value := some 0, unit := .tCO2e, evidence := "report#p42", applicabilitySource := "issuer declaration" }

def sampleOutcome := evaluate sample
example : sampleOutcome.verdict.state = VerdictState.passed := by unfold sampleOutcome evaluate; decide
example : sampleOutcome.ruleId = "IN-SEBI-BRSR-CORE-ENERGY-01" := by rfl
example : sampleOutcome.version = "2023" := by rfl
example : (evaluate { sample with subject := "   " }).issues.contains .missingSubject = true := by decide
example : (evaluate { sample with ruleId := "  " }).issues.contains .missingRule = true := by decide
example : (evaluate { sample with ruleId := "UNKNOWN" }).issues.contains .unknownRule = true := by decide
example : (evaluate { sample with evidence := " \t " }).issues.contains .missingEvidence = true := by decide
example : (evaluate { sample with value := none }).verdict.state = VerdictState.insufficientEvidence := by decide
example : (evaluate { sample with unit := .kgCO2e }).issues.contains .incompatibleUnit = true := by decide
example : (evaluate { sample with fiscalYear := 2023 }).verdict.state = VerdictState.notApplicable := by decide
example : (evaluate { sample with value := some 0 }).verdict.state = VerdictState.passed := by decide
example : (evaluate { sample with schemaVersion := 2 }).issues.contains .schemaVersion = true := by decide

end IndiaBRSR

import GlobalESGLean.Basic
import GlobalESGLean.Shared.TextEvidence
import GlobalESGLean.Assessment.Verdict
import GlobalESGLean.Service.IndiaBRSRFlow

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

/-- Bounded external request. Version identifies the caller's chosen rule set.
Applicability source is a caller-supplied attestation, not independently authenticated. -/
structure Request where
  schemaVersion : Nat
  ruleSetVersion : Nat
  ruleId : String
  jurisdiction : String
  subjectId : String
  measurement : Measurement
  evidenceReference : String
  applicabilitySource : String := ""
  industry : String := "unspecified"
  deriving DecidableEq, Repr

inductive Conclusion where
  | readyForRuleEvaluation | incomplete | rejected
  deriving DecidableEq, Repr

/-- Validation problems are explicit and machine-readable. -/
inductive ValidationIssue where
  | unsupportedSchemaVersion | unsupportedRuleSetVersion
  | missingRuleId | missingJurisdiction | missingIndustry | missingSubject
  | missingValue | missingEvidence | missingApplicabilitySource
  deriving DecidableEq, Repr

/-- Structured response includes traceable evidence and explicit human work items. -/
structure Response where
  ruleId : String
  conclusion : Conclusion
  issues : List ValidationIssue
  evidence : List String
  humanTodos : List String
  deriving DecidableEq, Repr

/-- ASCII boundary whitespace used by all public transport text checks. -/
def isSpace (c : Char) : Bool := GlobalESGLean.Shared.isEvidenceWhitespace c
def trimLeft : List Char → List Char
  | c :: cs => if isSpace c then trimLeft cs else c :: cs
  | [] => []
def trim (s : String) : String := List.asString (trimLeft ((trimLeft s.toList.reverse).reverse))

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
  if (trim r.ruleId).isEmpty then issues := issues ++ [.missingRuleId]
  if (trim r.jurisdiction).isEmpty then issues := issues ++ [.missingJurisdiction]
  if (trim r.subjectId).isEmpty then issues := issues ++ [.missingSubject]
  if r.measurement.value.isNone then issues := issues ++ [.missingValue]
  if (trim r.evidenceReference).isEmpty then issues := issues ++ [.missingEvidence]
  if (trim r.applicabilitySource).isEmpty then issues := issues ++ [.missingApplicabilitySource]
  if (trim r.industry).isEmpty then issues := issues ++ [.missingIndustry]
  let conclusion := if issues.isEmpty then .readyForRuleEvaluation else .incomplete
  let todos := if issues.isEmpty then
      ["Run the selected, version-matched substantive rule; human-review the source evidence."]
    else ["Resolve each validation issue; confirm unit compatibility and applicable period."]
  let evidence := if (trim r.evidenceReference).isEmpty then [] else [r.evidenceReference]
  return ({ ruleId := r.ruleId, conclusion := conclusion, issues := issues, evidence := evidence, humanTodos := todos } : Response)

/-- A missing value is surfaced as incomplete rather than treated as zero. -/
def missingValueExample : Response := validate
  { schemaVersion := 1, ruleSetVersion := 1, ruleId := "GHG-S1", jurisdiction := "global",
    subjectId := "example", measurement := ⟨none, .tCO2e⟩, evidenceReference := "source#p.1" }
example : missingValueExample.conclusion = .incomplete := by rfl
example : missingValueExample.issues = [.missingValue, .missingApplicabilitySource] := by rfl
example : (validate { schemaVersion := 1, ruleSetVersion := 1, ruleId := " GHG-S1 ", jurisdiction := " global ", subjectId := " subject ", measurement := ⟨some 1, .tCO2e⟩, evidenceReference := " evidence ", applicabilitySource := " disclosed " }).conclusion = .readyForRuleEvaluation := by decide
example : (validate { schemaVersion := 1, ruleSetVersion := 1, ruleId := "  ", jurisdiction := "global", subjectId := "subject", measurement := ⟨some 1, .tCO2e⟩, evidenceReference := "e", applicabilitySource := "declared" }).issues.contains .missingRuleId := by decide

example : (validate { schemaVersion := 1, ruleSetVersion := 1, ruleId := "R", jurisdiction := "global", subjectId := "subject", measurement := ⟨some 1, .tCO2e⟩, evidenceReference := "e", applicabilitySource := "s", industry := "　" }).issues.contains .missingIndustry := by decide
example : (validate { schemaVersion := 1, ruleSetVersion := 1, ruleId := "R", jurisdiction := "global", subjectId := "　", measurement := ⟨some 1, .tCO2e⟩, evidenceReference := "e", applicabilitySource := "s" }).issues.contains .missingSubject := by decide
example : (validate { schemaVersion := 1, ruleSetVersion := 1, ruleId := "R", jurisdiction := "global", subjectId := "subject", measurement := ⟨some 1, .tCO2e⟩, evidenceReference := "　", applicabilitySource := "s" }).issues.contains .missingEvidence := by decide
example : (validate { schemaVersion := 1, ruleSetVersion := 1, ruleId := "R", jurisdiction := "global", subjectId := "subject", measurement := ⟨some 1, .tCO2e⟩, evidenceReference := "e", applicabilitySource := "　" }).issues.contains .missingApplicabilitySource := by decide

end GlobalESGLean.Service.StructuredIO

/-! India BRSR-specific typed validation/evaluation adapter. Kept additive so the
original transport contract remains source-compatible. Strings here are external
claims; the model does not authenticate documents or legal applicability. -/


/-! India BRSR-specific typed validation/evaluation adapter. Strings and applicability
claims are external assertions; this model does not authenticate them. -/
namespace IndiaBRSR
open GlobalESGLean.Assessment

inductive MetricUnit where
  | MWh | tCO2e | kgCO2e | INR | INRCrore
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
  totalEnergyMWh : Option Nat
  unit : MetricUnit
  evidence : String
  applicabilitySource : String
  deriving Repr

inductive Issue where
  | schemaVersion | ruleVersion | missingRule | unknownRule | missingSubject | missingListingCategory
  | missingEvidence | missingValue | missingTotalEnergy | missingIndustry | missingApplicabilitySource | wrongMetric | incompatibleUnit | renewableExceedsTotal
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
def provision : String := "BRSR Core (internal rule-set label/version 2023): SEBI BRSR Format 2021, Section C, Principle 6 Leadership Indicator 1 (pp.26–27); bounded renewable-versus-total energy consistency screen"

def trim (s : String) : String := GlobalESGLean.Service.IndiaBRSRFlow.clean s

def toFlowInput (i : Input) : GlobalESGLean.Service.IndiaBRSRFlow.Input :=
  { schemaVersion := i.schemaVersion, ruleId := i.ruleId, ruleVersion := i.ruleVersion,
    subject := i.subject, industry := i.industry, listingCategory := i.listingCategory,
    financialYear := i.fiscalYear, metric := i.metric, value := i.value,
    totalEnergyMWh := i.totalEnergyMWh,
    unit := (match i.unit with
      | .MWh => GlobalESGLean.Service.IndiaBRSRFlow.InputUnit.MWh
      | .tCO2e => GlobalESGLean.Service.IndiaBRSRFlow.InputUnit.tCO2e
      | .kgCO2e => GlobalESGLean.Service.IndiaBRSRFlow.InputUnit.kgCO2e
      | .INR => GlobalESGLean.Service.IndiaBRSRFlow.InputUnit.INR
      | .INRCrore => GlobalESGLean.Service.IndiaBRSRFlow.InputUnit.INRCrore),
    evidence := i.evidence, declaredApplicabilitySource := i.applicabilitySource }

def applicable (i : Input) : Bool := GlobalESGLean.Service.IndiaBRSRFlow.applicable (toFlowInput i)

def mapIssue : GlobalESGLean.Service.IndiaBRSRFlow.Issue → Issue
  | .schema => .schemaVersion
  | .ruleVersion => .ruleVersion
  | .missingRule => .missingRule
  | .unknownRule => .unknownRule
  | .missingSubject => .missingSubject
  | .missingListingCategory => .missingListingCategory
  | .missingEvidence => .missingEvidence
  | .missingValue => .missingValue
  | .missingTotalEnergy => .missingTotalEnergy
  | .missingIndustry => .missingIndustry
  | .missingApplicabilitySource => .missingApplicabilitySource
  | .wrongMetric => .wrongMetric
  | .incompatibleUnit => .incompatibleUnit
  | .renewableExceedsTotal => .renewableExceedsTotal

def evaluate (i : Input) : Outcome :=
  let r := GlobalESGLean.Service.IndiaBRSRFlow.evaluate (toFlowInput i)
  { ruleId := r.ruleId
    version := r.version
    provision := r.provision
    sourceSummary := r.sourceSummary
    verdict := r.verdict
    issues := r.issues.map mapIssue
    evidence := r.evidence
    humanTodos := r.humanTodos }

def sample : Input := { schemaVersion := 1, ruleId := ruleId, ruleVersion := ruleVersion, subject := "Example issuer", industry := "manufacturing", listingCategory := "top-1000", fiscalYear := 2024, metric := "renewable-energy", value := some 0, totalEnergyMWh := some 100, unit := .MWh, evidence := "report#p42", applicabilitySource := "issuer declaration" }

def sampleOutcome := evaluate sample
example : (evaluate { sample with listingCategory := "　" }).issues.contains .missingListingCategory = true := by decide
example : (evaluate { sample with totalEnergyMWh := none }).issues.contains .missingTotalEnergy = true := by decide
example : (evaluate { sample with value := some 101 }).verdict.origin = ConclusionOrigin.computed := by decide
example : (evaluate { sample with ruleId := "UNKNOWN" }).sourceSummary = "" := by decide
example : (evaluate { sample with value := some 100, totalEnergyMWh := some 100 }).verdict.state = VerdictState.passed := by decide
example : (evaluate { sample with value := some 101, totalEnergyMWh := some 100 }).verdict.state = VerdictState.failed := by decide
example : (evaluate { sample with value := some 101, totalEnergyMWh := some 100 }).verdict.origin = ConclusionOrigin.computed := by decide
example : (evaluate { sample with value := some 101, totalEnergyMWh := some 100 }).issues = [.renewableExceedsTotal] := by decide
example : (evaluate { sample with value := some 101, totalEnergyMWh := some 100 }).verdict.reason = "Renewable energy exceeds total energy consumed (MWh)." := by decide
example : (evaluate { sample with unit := .tCO2e, value := some 101 }).issues.contains .renewableExceedsTotal = false := by decide
example : (evaluate { sample with ruleVersion := "unknown" }).version = "unknown" := by decide
example : (evaluate { sample with ruleVersion := "unknown" }).provision = "" := by decide
example : (evaluate { sample with ruleVersion := "unknown" }).issues.contains .ruleVersion = true := by decide
example : (evaluate { sample with subject := " " }).issues.contains .missingSubject = true := by decide
example : (evaluate { sample with ruleId := "UNKNOWN" }).provision = "" := by decide
example : (evaluate { sample with value := some 101 }).verdict.origin = ConclusionOrigin.computed := by decide
example : (evaluate { sample with value := some 101 }).issues = [.renewableExceedsTotal] := by decide
example : (evaluate { sample with ruleId := "UNKNOWN" }).provision = "" := by decide
example : (evaluate { sample with subject := "　" }).issues.contains .missingSubject = true := by decide
example : (evaluate { sample with value := some 100 }).verdict.state = VerdictState.passed := by decide
example : (evaluate { sample with value := some 0 }).verdict.state = VerdictState.passed := by decide
example : (evaluate { sample with value := none }).verdict.state = VerdictState.insufficientEvidence := by decide
example : (evaluate { sample with unit := .tCO2e }).verdict.state = VerdictState.insufficientEvidence := by decide
example : sampleOutcome.ruleId = "IN-SEBI-BRSR-CORE-ENERGY-01" := by rfl
example : sampleOutcome.version = "2023" := by rfl
example : (evaluate { sample with subject := "   " }).issues.contains .missingSubject = true := by decide
example : (evaluate { sample with ruleId := "  " }).issues.contains .missingRule = true := by decide
example : (evaluate { sample with ruleId := "UNKNOWN" }).issues.contains .unknownRule = true := by decide
example : (evaluate { sample with evidence := " \t " }).issues.contains .missingEvidence = true := by decide
example : (evaluate { sample with ruleId := "  IN-SEBI-BRSR-CORE-ENERGY-01 ", subject := " issuer ", evidence := " report#p42 " }).verdict.state = VerdictState.passed := by decide
example : (evaluate { sample with industry := " \t " }).issues.contains .missingIndustry = true := by decide
example : (evaluate { sample with applicabilitySource := "  " }).issues.contains .missingApplicabilitySource = true := by decide
example : (evaluate { sample with industry := "not-applicable" }).verdict.state = VerdictState.notApplicable := by decide
example : (evaluate { sample with value := none }).verdict.state = VerdictState.insufficientEvidence := by decide
example : (evaluate { sample with unit := .tCO2e }).issues.contains .incompatibleUnit = true := by decide
example : (evaluate { sample with totalEnergyMWh := none }).verdict.state = VerdictState.insufficientEvidence := by decide
example : (evaluate { sample with value := some 0, totalEnergyMWh := some 100 }).verdict.state = VerdictState.passed := by decide
example : (evaluate { sample with value := some 100, totalEnergyMWh := some 100 }).verdict.state = VerdictState.passed := by decide
example : (evaluate { sample with value := some 101, totalEnergyMWh := some 100 }).verdict.state = VerdictState.failed := by decide
example : (evaluate { sample with fiscalYear := 2023 }).verdict.state = VerdictState.notApplicable := by decide
example : (evaluate { sample with value := some 0 }).verdict.state = VerdictState.passed := by decide
example : (evaluate { sample with ruleId := "UNKNOWN", value := some 101 }).issues.contains .renewableExceedsTotal = false := by decide
example : (evaluate { sample with ruleId := "UNKNOWN", value := some 101 }).verdict.state = VerdictState.insufficientEvidence := by decide
example : (evaluate { sample with ruleVersion := "unknown", value := some 101 }).issues.contains .renewableExceedsTotal = false := by decide
example : (evaluate { sample with ruleVersion := "unknown", value := some 101 }).provision = "" := by decide
example : (evaluate { sample with industry := "not-applicable", value := some 101 }).issues.contains .renewableExceedsTotal = false := by decide
example : (evaluate { sample with industry := "not-applicable", value := some 101 }).verdict.state = VerdictState.notApplicable := by decide
example : (evaluate { sample with unit := .tCO2e, value := some 101, totalEnergyMWh := some 100 }).issues.contains .renewableExceedsTotal = false := by decide
example : (evaluate { sample with unit := .tCO2e, value := some 101, totalEnergyMWh := some 100 }).issues.contains .incompatibleUnit = true := by decide


end IndiaBRSR

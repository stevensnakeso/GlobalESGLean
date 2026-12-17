import GlobalESGLean.Basic
import GlobalESGLean.Assessment.Verdict
import GlobalESGLean.Units.Units
import GlobalESGLean.IndiaBRSRFormalization

/-! Executable, bounded India BRSR Core intake-to-verdict path. Transport values and
applicability declarations are external assertions; this model does not authenticate them. -/
namespace GlobalESGLean.Service.IndiaBRSRFlow

open GlobalESGLean.Assessment

inductive InputUnit where
  | tCO2e | kgCO2e | INR | INRCrore
  deriving DecidableEq, Repr

structure Input where
  schemaVersion : Nat
  ruleId : String
  ruleVersion : String
  subject : String
  industry : String
  listingCategory : String
  financialYear : Nat
  metric : String
  value : Option Nat
  unit : InputUnit
  evidence : String
  declaredApplicabilitySource : String
  deriving Repr

inductive Issue where
  | schema | ruleVersion | missingRule | unknownRule | missingSubject | missingEvidence
  | missingValue | incompatibleUnit
  deriving DecidableEq, Repr

structure Result where
  ruleId : String
  version : String
  provision : String
  sourceSummary : String
  verdict : RuleVerdict
  issues : List Issue
  evidence : List String
  humanTodos : List String
  deriving Repr

/-- ASCII boundary whitespace normalization used before required-text checks. -/
def whitespace (c : Char) : Bool := c == ' ' || c == '\t' || c == '\n' || c == '\r'
def dropWhitespace : List Char → List Char
  | c :: cs => if whitespace c then dropWhitespace cs else c :: cs
  | [] => []
def clean (s : String) : String :=
  List.asString ((dropWhitespace s.toList.reverse).reverse |> dropWhitespace)

def ruleKey : String := "IN-SEBI-BRSR-CORE-ENERGY-01"
def ruleVersion : String := "2023"
def expectedProvision : String := "BRSR Core: renewable energy within total energy (bounded model)"

/-- Test modelled applicable population, period, and externally declared applicability.
The source string remains in the result and is not independently validated. -/
def applicable (i : Input) : Bool :=
  clean i.listingCategory == "top-1000" && clean i.industry != "excluded" &&
  2024 ≤ i.financialYear && i.financialYear ≤ 2026 &&
  !(clean i.declaredApplicabilitySource).isEmpty

def compatible (i : Input) : Bool :=
  clean i.metric == "renewable-energy" && i.unit == .tCO2e

def evaluate (i : Input) : Result := Id.run do
  let mut issues : List Issue := []
  if i.schemaVersion != 1 then issues := issues ++ [.schema]
  if clean i.ruleVersion != ruleVersion then issues := issues ++ [.ruleVersion]
  if (clean i.ruleId).isEmpty then issues := issues ++ [.missingRule]
  else if clean i.ruleId != ruleKey then issues := issues ++ [.unknownRule]
  if (clean i.subject).isEmpty then issues := issues ++ [.missingSubject]
  if (clean i.evidence).isEmpty then issues := issues ++ [.missingEvidence]
  if i.value.isNone then issues := issues ++ [.missingValue]
  if !compatible i then issues := issues ++ [.incompatibleUnit]
  let state := if !issues.isEmpty then VerdictState.insufficientEvidence
    else if !applicable i then VerdictState.notApplicable
    else match i.value with
      | none => VerdictState.insufficientEvidence
      | some _ => VerdictState.passed
  let reason := if !issues.isEmpty then "Input validation failed; see explicit issues."
    else if !applicable i then "Outside modelled listing/industry/financial-year applicability; external declaration retained."
    else "Renewable energy observation received in compatible tCO2e unit; this intake rule records presence, not target achievement."
  let todos := if state == VerdictState.passed then
      ["Human reviewer: verify source evidence, reporting boundary, and operative SEBI applicability."]
    else ["Resolve validation/applicability issues and obtain human review of source documents."]
  let v : RuleVerdict := { ruleId := ruleKey, state := state, origin := (if state == VerdictState.passed then ConclusionOrigin.computed else ConclusionOrigin.humanDeclared), reason := reason }
  return { ruleId := ruleKey, version := ruleVersion, provision := expectedProvision, sourceSummary := "SEBI BRSR Core 2023 circular; local bounded model; applicability source: " ++ clean i.declaredApplicabilitySource, verdict := v, issues := issues, evidence := if (clean i.evidence).isEmpty then [] else [clean i.evidence], humanTodos := todos }

/-- Illustrative intake; all transport values are external assertions. -/
def sample : Input := { schemaVersion := 1, ruleId := ruleKey, ruleVersion := ruleVersion, subject := "Example issuer", industry := "manufacturing", listingCategory := "top-1000", financialYear := 2024, metric := "renewable-energy", value := some 0, unit := .tCO2e, evidence := "report#p42", declaredApplicabilitySource := "issuer applicability declaration" }

def executedResult : Result := evaluate sample

example : executedResult.verdict.state = VerdictState.passed := by unfold executedResult evaluate; decide
example : executedResult.ruleId = "IN-SEBI-BRSR-CORE-ENERGY-01" := by unfold executedResult evaluate; decide
example : executedResult.version = "2023" := by unfold executedResult evaluate; decide
example : (evaluate { sample with subject := "   " }).issues.contains .missingSubject = true := by decide
example : (evaluate { sample with ruleId := "  " }).issues.contains .missingRule = true := by decide
example : (evaluate { sample with evidence := " \t " }).issues.contains .missingEvidence = true := by decide
example : (evaluate { sample with value := none }).verdict.state = VerdictState.insufficientEvidence := by decide
example : (evaluate { sample with unit := .kgCO2e }).issues.contains .incompatibleUnit = true := by decide
example : (evaluate { sample with financialYear := 2023 }).verdict.state = VerdictState.notApplicable := by decide
example : (evaluate { sample with value := some 0 }).verdict.state = VerdictState.passed := by decide

end GlobalESGLean.Service.IndiaBRSRFlow

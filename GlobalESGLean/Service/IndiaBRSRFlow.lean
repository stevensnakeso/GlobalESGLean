import GlobalESGLean.Basic
import GlobalESGLean.Shared.TextEvidence
import GlobalESGLean.Assessment.Verdict
import GlobalESGLean.Units.Units
import GlobalESGLean.IndiaBRSRFormalization

/-! Executable, bounded India BRSR Core intake-to-verdict path. Transport values and
applicability declarations are external assertions; this model does not authenticate them. -/
namespace GlobalESGLean.Service.IndiaBRSRFlow

open GlobalESGLean.Assessment

inductive InputUnit where
  | MWh | tCO2e | kgCO2e | INR | INRCrore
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
  totalEnergyMWh : Option Nat
  unit : InputUnit
  evidence : String
  declaredApplicabilitySource : String
  deriving Repr

inductive Issue where
  | schema | ruleVersion | missingRule | unknownRule | missingSubject | missingEvidence | missingListingCategory
  | missingValue | missingTotalEnergy | missingIndustry | missingApplicabilitySource | wrongMetric | incompatibleUnit | renewableExceedsTotal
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

 /-- ASCII and ideographic boundary whitespace normalization. -/
def whitespace (c : Char) : Bool := GlobalESGLean.Shared.isEvidenceWhitespace c
def dropWhitespace : List Char → List Char
  | c :: cs => if whitespace c then dropWhitespace cs else c :: cs
  | [] => []
def clean (s : String) : String :=
  List.asString ((dropWhitespace s.toList.reverse).reverse |> dropWhitespace)

def ruleKey : String := "IN-SEBI-BRSR-CORE-ENERGY-01"
def ruleVersion : String := "2023"
def expectedProvision : String := "SEBI BRSR Format 2021, Section C, Principle 6 Leadership Indicator 1 (pp.26–27): renewable and non-renewable energy breakdown"

/-- Test modelled applicable population, period, and externally declared applicability.
The source string remains in the result; MWh is a model convention and top-1000/FY2024-26 are demonstration assumptions. -/
def applicable (i : Input) : Bool :=
  clean i.listingCategory == "top-1000" && clean i.industry != "excluded" &&
  2024 ≤ i.financialYear && i.financialYear ≤ 2026 &&
  !(clean i.declaredApplicabilitySource).isEmpty

def compatible (i : Input) : Bool := i.unit == .MWh
def metricCompatible (i : Input) : Bool := clean i.metric == "renewable-energy"

def evaluate (i : Input) : Result := Id.run do
  let knownRule := clean i.ruleId == ruleKey
  let knownVersion := clean i.ruleVersion == ruleVersion
  let identityValid := i.schemaVersion == 1 && knownRule && knownVersion
  let mut issues : List Issue := []
  -- Stage 1: identity/version gates provision resolution and rule-specific outcomes.
  if i.schemaVersion != 1 then issues := issues ++ [.schema]
  if !knownVersion then issues := issues ++ [.ruleVersion]
  if (clean i.ruleId).isEmpty then issues := issues ++ [.missingRule]
  else if !knownRule then issues := issues ++ [.unknownRule]
  -- Stage 2: required non-evidence inputs.
  if (clean i.listingCategory).isEmpty then issues := issues ++ [.missingListingCategory]
  if (clean i.subject).isEmpty then issues := issues ++ [.missingSubject]
  if (clean i.industry).isEmpty then issues := issues ++ [.missingIndustry]
  if (clean i.declaredApplicabilitySource).isEmpty then issues := issues ++ [.missingApplicabilitySource]
  if i.value.isNone then issues := issues ++ [.missingValue]
  if i.totalEnergyMWh.isNone then issues := issues ++ [.missingTotalEnergy]
  if !metricCompatible i then issues := issues ++ [.wrongMetric]
  let requiredValid := !(issues.any fun x => x == .missingListingCategory || x == .missingSubject || x == .missingIndustry || x == .missingApplicabilitySource || x == .missingValue || x == .missingTotalEnergy || x == .wrongMetric)
  -- Stage 3: applicability before any rule arithmetic; explicit non-applicability skips it.
  let explicitlyNA := clean i.industry == "not-applicable"
  let inScope := applicable i
  let mut withinTotal := true
  if identityValid && requiredValid && inScope && !explicitlyNA then
    -- Stage 4: unit validation before bounded integer comparison.
    if !compatible i then issues := issues ++ [.incompatibleUnit]
    else
      withinTotal := match i.value, i.totalEnergyMWh with
        | some renewable, some total => decide (renewable ≤ total)
        | _, _ => true
      if !withinTotal then issues := issues ++ [.renewableExceedsTotal]
  -- Stage 5: evidence and verdict.
  if (clean i.evidence).isEmpty then issues := issues ++ [.missingEvidence]
  let inputInvalid := !identityValid || !requiredValid || (clean i.evidence).isEmpty || issues.contains .incompatibleUnit
  let state := if explicitlyNA then VerdictState.notApplicable else if inputInvalid then VerdictState.insufficientEvidence else if !inScope then VerdictState.notApplicable else if withinTotal then VerdictState.passed else VerdictState.failed
  let reason := if explicitlyNA then "Explicitly declared not-applicable industry; business judgment skipped; human review required." else if inputInvalid then "Identity, required-input, unit, or evidence validation failed; see explicit issues." else if !inScope then "Outside demonstration applicability assumptions; external declaration retained." else if withinTotal then "Renewable energy does not exceed total energy consumed (MWh)." else "Renewable energy exceeds total energy consumed (MWh)."
  let todos := if state == VerdictState.passed then ["Human reviewer: verify source evidence, reporting boundary, and operative SEBI applicability."] else ["Resolve validation/applicability issues and obtain human review of source documents."]
  let v : RuleVerdict := { ruleId := clean i.ruleId, state := state, origin := (if inputInvalid then ConclusionOrigin.humanDeclared else ConclusionOrigin.computed), reason := reason }
  return { ruleId := i.ruleId, version := i.ruleVersion, provision := if identityValid then expectedProvision else "", sourceSummary := if identityValid then "SEBI BRSR Format 2021, Section C (from p.8), Principle 6 total energy (p.22), Leadership Indicators item 1 (pp.26–27). Source units are Joules or multiples; MWh is the local model convention. The renewable ≤ total check is a derived consistency check on those energy disclosures, not a quoted threshold. Top-1000 and FY2024-26 are demonstration assumptions; applicability source: " ++ clean i.declaredApplicabilitySource else "", verdict := v, issues := issues, evidence := if (clean i.evidence).isEmpty then [] else [clean i.evidence], humanTodos := todos }

/-- Illustrative intake; all transport values are external assertions. -/
def sample : Input := { schemaVersion := 1, ruleId := ruleKey, ruleVersion := ruleVersion, subject := "Example issuer", industry := "manufacturing", listingCategory := "top-1000", financialYear := 2024, metric := "renewable-energy", value := some 0, totalEnergyMWh := some 100, unit := .MWh, evidence := "report#p42", declaredApplicabilitySource := "issuer applicability declaration" }

def executedResult : Result := evaluate sample

example : executedResult.verdict.state = VerdictState.passed := by unfold executedResult evaluate; decide
example : executedResult.ruleId = "IN-SEBI-BRSR-CORE-ENERGY-01" := by unfold executedResult evaluate; decide
example : executedResult.version = "2023" := by unfold executedResult evaluate; decide
example : (evaluate { sample with listingCategory := " " }).issues.contains .missingListingCategory = true := by decide
example : (evaluate { sample with listingCategory := "　" }).issues.contains .missingListingCategory = true := by decide
example : (evaluate { sample with subject := "　" }).issues.contains .missingSubject = true := by decide
example : (evaluate { sample with industry := "　" }).issues.contains .missingIndustry = true := by decide
example : (evaluate { sample with declaredApplicabilitySource := "　" }).issues.contains .missingApplicabilitySource = true := by decide
example : (evaluate { sample with evidence := "　" }).issues.contains .missingEvidence = true := by decide
example : (evaluate { sample with value := some 101 }).verdict.origin = ConclusionOrigin.computed := by decide
example : (evaluate { sample with value := some 101 }).issues = [.renewableExceedsTotal] := by decide
example : (evaluate { sample with value := some 101, totalEnergyMWh := some 100 }).verdict.state = VerdictState.failed := by decide
example : (evaluate { sample with value := some 101, totalEnergyMWh := some 100 }).verdict.origin = ConclusionOrigin.computed := by decide
example : (evaluate { sample with value := some 101, totalEnergyMWh := some 100 }).issues = [.renewableExceedsTotal] := by decide
example : (evaluate { sample with value := some 101, totalEnergyMWh := some 100 }).verdict.reason = "Renewable energy exceeds total energy consumed (MWh)." := by decide
example : (evaluate { sample with unit := .tCO2e, value := some 101 }).issues.contains .renewableExceedsTotal = false := by decide
example : (evaluate { sample with unit := .tCO2e, value := some 101 }).issues.contains .incompatibleUnit = true := by decide
example : (evaluate { sample with unit := .tCO2e, value := some 101 }).verdict.state = VerdictState.insufficientEvidence := by decide
example : (evaluate { sample with ruleVersion := "unknown" }).provision = "" := by decide
example : (evaluate { sample with ruleVersion := "unknown" }).version = "unknown" := by decide
example : (evaluate { sample with ruleVersion := "unknown" }).issues.contains .ruleVersion = true := by decide
example : (evaluate { sample with subject := " " }).issues.contains .missingSubject = true := by decide
example : (evaluate { sample with ruleId := "UNKNOWN" }).provision = "" := by decide
example : (evaluate { sample with ruleId := "UNKNOWN" }).sourceSummary = "" := by decide
example : (evaluate { sample with industry := "　" }).issues.contains .missingIndustry = true := by decide
example : (evaluate { sample with ruleId := "  " }).issues.contains .missingRule = true := by decide
example : (evaluate { sample with evidence := " \t " }).issues.contains .missingEvidence = true := by decide
example : (evaluate { sample with ruleId := "  IN-SEBI-BRSR-CORE-ENERGY-01 ", subject := " issuer ", evidence := " report#p42 " }).verdict.state = VerdictState.passed := by decide
example : (evaluate { sample with industry := " \t " }).issues.contains .missingIndustry = true := by decide
example : (evaluate { sample with declaredApplicabilitySource := "  " }).issues.contains .missingApplicabilitySource = true := by decide
example : (evaluate { sample with industry := "not-applicable" }).verdict.state = VerdictState.notApplicable := by decide
example : (evaluate { sample with value := none }).verdict.state = VerdictState.insufficientEvidence := by decide
example : (evaluate { sample with unit := .tCO2e }).issues.contains .incompatibleUnit = true := by decide
example : (evaluate { sample with totalEnergyMWh := none }).verdict.state = VerdictState.insufficientEvidence := by decide
example : (evaluate { sample with value := some 0, totalEnergyMWh := some 100 }).verdict.state = VerdictState.passed := by decide
example : (evaluate { sample with value := some 100, totalEnergyMWh := some 100 }).verdict.state = VerdictState.passed := by decide
example : (evaluate { sample with value := some 101, totalEnergyMWh := some 100 }).verdict.state = VerdictState.failed := by decide
example : (evaluate { sample with financialYear := 2023 }).verdict.state = VerdictState.notApplicable := by decide
example : (evaluate { sample with ruleId := "unknown", value := some 101 }).issues.contains .renewableExceedsTotal = false := by decide
example : (evaluate { sample with ruleId := "unknown", value := some 101 }).verdict.state = VerdictState.insufficientEvidence := by decide
example : (evaluate { sample with ruleVersion := "unknown", value := some 101 }).issues.contains .renewableExceedsTotal = false := by decide
example : (evaluate { sample with ruleVersion := "unknown", value := some 101 }).provision = "" := by decide
example : (evaluate { sample with industry := "not-applicable", value := some 101 }).issues.contains .renewableExceedsTotal = false := by decide
example : (evaluate { sample with industry := "not-applicable", value := some 101 }).verdict.state = VerdictState.notApplicable := by decide
example : (evaluate { sample with unit := .tCO2e, value := some 101, totalEnergyMWh := some 100 }).issues.contains .renewableExceedsTotal = false := by decide
example : (evaluate { sample with unit := .tCO2e, value := some 101, totalEnergyMWh := some 100 }).issues.contains .incompatibleUnit = true := by decide


end GlobalESGLean.Service.IndiaBRSRFlow

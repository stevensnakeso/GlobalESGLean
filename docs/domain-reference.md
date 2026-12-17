# Domain inputs, assumptions, counterexamples, and outputs

This note is explanatory, not a substitute for source text. The Lean modules encode selected bounded interpretations only; they do not establish legal compliance. All calculations use nonnegative integer units unless expressly stated. Integer division floors.

## SBTi Corporate Net-Zero

**Inputs:** selected target attributes and version metadata in `Standards/SBTi/NetZeroV1_1.lean` and `NetZeroV1_3_2.lean`; integer target horizons/coverage and boolean evidence fields where defined. **Assumptions:** values are already normalized to the module's integer scale; source attestations are caller-supplied. The v1.3.2 metadata carries forward criteria from v1.1 as documented, not as a proof about legal text. **Counterexamples:** an out-of-range coverage/horizon, missing evidence, or choosing a different edition cannot be repaired by arithmetic; do not coerce missing data to zero. **Outputs:** predicates and computed booleans expose selected checks, not a complete SBTi validation or target approval.

## PCAF Part A

**Inputs:** asset class, exposure outstanding amount, borrower/project total equity and debt, Scope 1/2/3 emissions and data-quality score. **Assumptions:** quantities share compatible scaled integer units; attribution is basis points; floors occur at integer division; denominator zero yields `none`; score range is 1–5. Asset-class-specific rules and factors are not all formalized. **Counterexamples:** zero denominator produces unavailable attribution; score 0 or 6 violates `ValidScore`; the sample loan's arithmetic is illustrative only. **Outputs:** optional attribution and financed emissions, weighted-score numerator/denominator, and selected portfolio evidence predicate. `none` is not zero emissions.

## GHG Protocol

**Inputs:** facility gross tCO2e, ownership basis points/control indicators, inventory scope totals and evidence booleans. **Assumptions:** nonnegative integer tonnes, source gases converted upstream, selected consolidation approach is explicit. Scope 1/2/3 remain separate; trading offsets do not silently reduce gross values. **Counterexamples:** ownership >10,000 basis points is invalid; a zero-share facility contributes zero under equity share; major base-year structural/method change without recalculation fails the selected predicate. **Outputs:** attributed quantity, scope classification, totals and selected reporting predicates. This is not a full inventory or assurance opinion.

## Cross-jurisdiction comparisons

**Inputs:** explicitly sourced applicability triggers, intensity denominator labels and citations. **Assumptions:** compare only the listed source-supported distinctions. No shared thresholds, population, effective period, or legal equivalence is inferred. **Counterexamples:** India market-cap rank, UAE annual emissions threshold and ESRS employee-based phase-in are different trigger types; equal labels elsewhere do not imply equal consequences. **Outputs:** metadata and simple taxonomy propositions; these are not entity-specific applicability decisions.

## Minimal downstream use

`GlobalESGLean/Validation/DomainReferenceExamples.lean` is the executable example module. It defines two deliberately distinct requests and proves their outcomes: `completeDomainReference_is_ready` and `completeDomainReference_has_no_issues` establish that a complete request (including a nonempty `applicabilitySource`) is ready for rule evaluation; `missingDomainReference_is_incomplete` and `missingDomainReference_reports_applicability` establish that omitting that field remains incomplete with the precise `missingApplicabilitySource` issue. These are Lean assertions, not output-only demonstrations.

```lean
import GlobalESGLean.All
import GlobalESGLean.Service.StructuredIO
open GlobalESGLean.Service.StructuredIO

def completeInput : Request :=
  { schemaVersion := 1, ruleSetVersion := 1, ruleId := "GHG-S1", jurisdiction := "global",
    subjectId := "demo", measurement := ⟨some 12, .tCO2e⟩,
    evidenceReference := "report.pdf#p.4", applicabilitySource := "report.pdf#p.2",
    industry := "manufacturing" }
def missingApplicabilityInput : Request :=
  { schemaVersion := 1, ruleSetVersion := 1, ruleId := "GHG-S1", jurisdiction := "global",
    subjectId := "demo", measurement := ⟨some 12, .tCO2e⟩,
    evidenceReference := "report.pdf#p.4", industry := "manufacturing" }
example : (validate completeInput).conclusion = .readyForRuleEvaluation := by decide
example : (validate missingApplicabilityInput).conclusion = .incomplete := by decide
example : (validate missingApplicabilityInput).issues = [.missingApplicabilitySource] := by decide
```

Prefer the domain imports (`GlobalESGLean.Standards.SBTi`, `.PCAF`, `.GHGProtocol`) when broad import cost is undesirable. The service schema is a typed Lean interface, not JSON parsing/serialization or a network API; adapters must validate rule-specific units and applicable periods.

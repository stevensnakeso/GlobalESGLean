import GlobalESGLean.Sources.EU.ESRSAmendment2025

/-!
# ESRS consolidated reference, header 01.01.2025

Source: official_sources/europe/EU/history/ESRS_consolidated_2025-01-01_en.pdf;
SHA-256 a98a3351d1ba. CELEX 02023R2772, consolidated Commission Delegated
Regulation (EU) 2023/2772; European Commission; EU/EEA; all ESG dimensions.
This is a documentation tool, not an independently enacted instrument (PDF page 1).
The header says 01.01.2025 but page 1 explicitly lists amendment 2025/1416,
published 10.11.2025, and corrigendum OJ L 90241 of 19.04.2024. The visible M1
insertions are therefore NOT evidence that the amendment was known in January
2025. We retain both the header and included-act metadata without attempting to
resolve that publisher dating convention. ESRS.lean models selected B-marked core;
ESRSAmendment2025.lean separately models M1 and its application conditions.

This module adds selected base-text ESRS 1/2 reporting obligations, E1-6 AR46
inventory refresh, and E3-4 water metrics from the consolidated reference. It is
not a complete reproduction of the 284-page reference or Annex II glossary.
-/
namespace GlobalESGLean.Sources.EU.ESRSConsolidated2025

/-- Version markers actually printed by this reference; no chronology is inferred. -/
structure ConsolidationMetadata where
  printedHeaderDate : String
  baseAct : String
  includedAmendment : String
  amendmentPublicationDate : String
  corrigendumPublicationDate : String
  independentLegalEffect : Bool
  deriving DecidableEq, Repr

/-- The reference's explicit, potentially surprising version information. -/
def reference : ConsolidationMetadata :=
  ⟨"01.01.2025", "2023/2772", "2025/1416", "10.11.2025", "19.04.2024", false⟩

/-- Selected ESRS 1 paragraph 73 / ESRS 2 BP-1 and BP-2 attestations. -/
structure PreparationEvidence where
  financialReportingPeriodAligned : Bool
  individualOrConsolidatedBasisDisclosed : Bool
  valueChainCoverageDisclosed : Bool
  usedValueChainProxies : Bool
  proxyMetricsBasisAccuracyDisclosed : Bool
  improvementsDisclosedWhereApplicable : Bool
  changedTimeHorizons : Bool
  definitionsAndReasonsDisclosed : Bool
  deriving DecidableEq, Repr

/-- Conditional preparation obligations; proxy improvement disclosure is attested as
satisfied where applicable, rather than assumed required in every circumstance. -/
def preparationObligations (e : PreparationEvidence) : Prop :=
  e.financialReportingPeriodAligned = true ∧
  e.individualOrConsolidatedBasisDisclosed = true ∧ e.valueChainCoverageDisclosed = true ∧
  (e.usedValueChainProxies = true → e.proxyMetricsBasisAccuracyDisclosed = true ∧
    e.improvementsDisclosedWhereApplicable = true) ∧
  (e.changedTimeHorizons = true → e.definitionsAndReasonsDisclosed = true)

/-- Selected ESRS 1 paragraphs 132–135 transition evidence, not a permission to
omit EU-legislation-derived metrics or to omit the explanation itself. -/
structure ValueChainTransition where
  reportingOrdinal : Nat
  informationUnavailable : Bool
  effortsReasonsPlansExplained : Bool
  euDerivedDatapointsRetained : Bool
  deriving DecidableEq, Repr

/-- First-three-year bounded transition gate, including the missing-information
explanation. Year zero is invalid; all non-modeled qualitative rules still apply. -/
def transitionGate (v : ValueChainTransition) : Prop :=
  1 ≤ v.reportingOrdinal ∧ v.reportingOrdinal ≤ 3 ∧
  v.euDerivedDatapointsRetained = true ∧
  (v.informationUnavailable = true → v.effortsReasonsPlansExplained = true)

/-- The transition gate never permits losing EU-derived datapoints. -/
theorem transition_retains_eu_datapoints (v : ValueChainTransition) (h : transitionGate v) :
    v.euDerivedDatapointsRetained = true := h.2.2.1

/-- E1-6 AR46(f): elapsed whole years since the last full Scope 3 inventory,
with a significant-event flag and current-year significant-category update. -/
structure Scope3Refresh where
  yearsSinceFullInventory : Nat
  significantEventOrChange : Bool
  fullInventoryUpdatedNow : Bool
  significantCategoriesUpdatedThisYear : Bool
  deriving DecidableEq, Repr

/-- A full Scope 3 refresh is triggered at least every three years or by significant
change; annual significant-category updates remain separately mandatory. -/
def refreshObligations (r : Scope3Refresh) : Prop :=
  r.significantCategoriesUpdatedThisYear = true ∧
  (3 ≤ r.yearsSinceFullInventory ∨ r.significantEventOrChange = true →
    r.fullInventoryUpdatedNow = true)

/-- Selected E3-4 paragraphs 28–29 metrics for own operations. Changes in stored
water are signed; recycling may exceed consumption through repeated reuse, so no
unsupported recycled≤consumed rule is imposed. -/
structure WaterMetrics where
  consumedM3 : Nat
  consumedAtWaterRiskM3 : Nat
  recycledAndReusedM3 : Nat
  storedM3 : Nat
  storageChangeM3 : Int
  netRevenueEUR : Nat
  contextMethodsAndAssumptionsDisclosed : Bool
  deriving DecidableEq, Repr

/-- Water-risk consumption is a subset of total consumption: an accounting
consistency check, not a legal threshold for sustainable performance. -/
def waterSubsetConsistent (w : WaterMetrics) : Prop := w.consumedAtWaterRiskM3 ≤ w.consumedM3

/-- E3-4 paragraph 29 water intensity in m³ per million EUR net revenue;
integer floor division and zero-denominator behavior are explicit. -/
def waterIntensity (w : WaterMetrics) : Option Nat :=
  if w.netRevenueEUR = 0 then none else some (w.consumedM3 * 1000000 / w.netRevenueEUR)

/-- Selected water check requires context and numeric consistency, not low water
use; whether E3 is material and whether a datum may be omitted is external. -/
def selectedWaterCheck (w : WaterMetrics) : Bool :=
  decide (w.consumedAtWaterRiskM3 ≤ w.consumedM3) && w.contextMethodsAndAssumptionsDisclosed

/-- Phase-in duration in the consolidated text explicitly delegates to M1, not
silently to the unamended 2023 timetable. -/
def consolidatedOmissionYears (c : ESRSAmendment2025.Context)
    (item : ESRSAmendment2025.PhaseInItem) : Nat :=
  ESRSAmendment2025.amendedOmissionYears c item

/-- The consolidated wrapper retains the amendment's semantics definitionally. -/
theorem consolidation_preserves_amendment (c : ESRSAmendment2025.Context)
    (item : ESRSAmendment2025.PhaseInItem) :
    consolidatedOmissionYears c item = ESRSAmendment2025.amendedOmissionYears c item := rfl

/-- Illustrative water metrics; not a real undertaking, storage may decrease. -/
def sampleWater : WaterMetrics := ⟨500, 200, 700, 50, -10, 2000000, true⟩

/-- Illustrative compliant inventory-refresh attestation at the three-year trigger. -/
def sampleRefresh : Scope3Refresh := ⟨3, false, true, true⟩

example : selectedWaterCheck sampleWater = true := by decide
example : waterIntensity sampleWater = some 250 := by decide
example : waterIntensity { sampleWater with netRevenueEUR := 0 } = none := by decide
example : refreshObligations sampleRefresh := by unfold refreshObligations; decide
example : ¬ refreshObligations { sampleRefresh with fullInventoryUpdatedNow := false } := by unfold refreshObligations; decide


/-- Reporting-period key for selecting the documented ESRS text family. -/
def textVersionForFinancialYear (financialYearStart : Nat) : String :=
  if financialYearStart < 20250101 then "base-2023" else "amendment-2025-1416"

/-- The amendment is not assigned before its stated Article 2 start. -/
theorem version_before_boundary : textVersionForFinancialYear 20241231 = "base-2023" := by decide
/-- The amendment enters at the stated first applicable start date. -/
theorem version_at_boundary : textVersionForFinancialYear 20250101 = "amendment-2025-1416" := by decide
/-- No unbounded interpretation of the amendment's date is made here. -/
theorem version_after_boundary : textVersionForFinancialYear 20261231 = "amendment-2025-1416" := by decide

/-- One selector links the base, consolidation, and quick-fix text by reporting period. -/
def reportingTextVersion (financialYearStart : Nat) : String :=
  if ESRS.baseTextForFinancialYear financialYearStart then ESRS.baseTextVersion
  else ESRSAmendment2025.textVersionForFinancialYear financialYearStart
example : reportingTextVersion 20241231 = ESRS.baseTextVersion := by decide
example : reportingTextVersion 20250101 = ESRSAmendment2025.textVersionForFinancialYear 20250101 := by decide
example : reportingTextVersion 20250101 = "amendment-2025-1416" := by decide


/-- Fixed subject facts used to exercise actual Appendix C phase-in predicates across periods. -/
def periodSubject : ESRSAmendment2025.Context :=
  ⟨500, true, 1, 20241231⟩

/-- Period selection preserves version, actual omission verdict, and its provision basis. -/
structure PeriodRuleResult where
  version : String
  mayOmitOwnWorkforce : Bool
  basis : String
  deriving DecidableEq, Repr

/-- Evaluate the selected version's own phase-in rule for the fixed subject. The base
predicate is its modeled Appendix C duration; M1 delegates to `mayOmit`. -/
def evaluatePeriod (financialYearStart reportingOrdinal : Nat) : PeriodRuleResult :=
  if financialYearStart < 20250101 then
    { version := ESRS.baseTextVersion,
      mayOmitOwnWorkforce := decide (1 ≤ reportingOrdinal ∧ reportingOrdinal ≤ ESRSAmendment2025.baseOmissionYears periodSubject.averageEmployees ESRSAmendment2025.PhaseInItem.ownWorkforceAll),
      basis := "ESRS 1 Appendix C (base text)" }
  else
    let c := { periodSubject with financialYearStart := financialYearStart, reportingYearOrdinal := reportingOrdinal }
    { version := ESRSAmendment2025.textVersionForFinancialYear financialYearStart,
      mayOmitOwnWorkforce :=
        if 20250101 ≤ c.financialYearStart ∧ 1 ≤ c.reportingYearOrdinal ∧
            c.reportingYearOrdinal ≤
              ESRSAmendment2025.amendedOmissionYears c
                ESRSAmendment2025.PhaseInItem.ownWorkforceAll
        then true else false,
      basis := "ESRS 1 Appendix C as amended by Regulation (EU) 2025/1416, Article 2" }

/-- Boundary-period results: day before, first applicable date, final transition year, next year. -/
example : evaluatePeriod 20241231 1 = ⟨"base-2023", true, "ESRS 1 Appendix C (base text)"⟩ := by decide
example : evaluatePeriod 20250101 1 = ⟨"amendment-2025-1416", true, "ESRS 1 Appendix C as amended by Regulation (EU) 2025/1416, Article 2"⟩ := by decide
example : evaluatePeriod 20270101 3 = ⟨"amendment-2025-1416", true, "ESRS 1 Appendix C as amended by Regulation (EU) 2025/1416, Article 2"⟩ := by decide
example : evaluatePeriod 20280101 4 = ⟨"amendment-2025-1416", false, "ESRS 1 Appendix C as amended by Regulation (EU) 2025/1416, Article 2"⟩ := by decide



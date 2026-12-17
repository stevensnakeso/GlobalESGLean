import GlobalESGLean.Sources.EU.ESRS

/-!
# ESRS quick-fix amendment, retained as a separate version

Source: official_sources/europe/EU/history/ESRS-amendment_2025-1416_en.pdf;
SHA-256 d5a72faf2fb1. CELEX 32025R1416, Commission Delegated Regulation
(EU) 2025/1416 of 11 July 2025, published 10 November 2025; European Commission;
EU/EEA; environmental, social and governance disclosures.
Article 1 replaces ESRS 1 Appendix C and the introductory wording of ESRS 2
paragraph 17; Article 2 applies to financial years beginning on/after 1 January
2025. This is not a rewrite of ESRS.lean or a new CSRD population definition.

Cohort membership (Article 5(2)(a), individual or consolidated reporting) is an
external legal attestation: the model deliberately does not equate it with every
undertaking reporting in 2024. Ordinal reporting years are one-based. Selected
phase-ins are encoded with their exact subject boundaries; unmodeled rows include
SBM-1 sector disclosures and qualitative-only alternatives for financial effects.
-/
namespace GlobalESGLean.Sources.EU.ESRSAmendment2025

/-- Reporting context; employees are the average at the balance-sheet date,
on a consolidated basis where applicable. -/
structure Context where
  averageEmployees : Nat
  firstWaveArticle5a : Bool
  reportingYearOrdinal : Nat
  financialYearStart : Nat
  deriving DecidableEq, Repr

/-- Selected Appendix C rows; partial rows are not permissions to omit an entire standard. -/
inductive PhaseInItem where
  | scope3AndTotal | ownWorkforceAll | biodiversityAll | valueChainWorkersAll
  | communitiesAll | consumersAll | sbm3FinancialEffects | climateFinancialEffects
  | pollutionFinancialEffects | waterFinancialEffects | circularFinancialEffects
  | biodiversityFinancialEffects | nonemployeeCharacteristics | bargainingNonEEA
  | socialProtection | disabilities | training | healthIllnessDaysLost
  | healthNonemployees | workLifeBalance
  deriving DecidableEq, Repr

/-- Number of reporting years eligible for the selected omission under the base
Appendix C. It is kept separate from amended durations, not overwritten. -/
def baseOmissionYears (employees : Nat) : PhaseInItem → Nat
  | .scope3AndTotal | .ownWorkforceAll => if employees ≤ 750 then 1 else 0
  | .biodiversityAll | .valueChainWorkersAll | .communitiesAll | .consumersAll =>
      if employees ≤ 750 then 2 else 0
  | _ => 1

/-- Amended Appendix C durations. Scope 3/total and whole S1 retain the 750 cap;
whole E4/S2/S3/S4 extend to first-wave entities of any size. E4-6's separate row
retains one year (whole-E4 permission is independently applicable). -/
def amendedOmissionYears (c : Context) (item : PhaseInItem) : Nat :=
  match item with
  | .scope3AndTotal | .ownWorkforceAll =>
      if c.averageEmployees ≤ 750 then (if c.firstWaveArticle5a then 3 else 1) else 0
  | .biodiversityAll | .valueChainWorkersAll | .communitiesAll | .consumersAll =>
      if c.firstWaveArticle5a then 3 else (if c.averageEmployees ≤ 750 then 2 else 0)
  | .biodiversityFinancialEffects => 1
  | _ => if c.firstWaveArticle5a then 3 else 1

/-- Article 2 applicability and a positive one-based reporting ordinal are required;
this permits omission only of the identified row, not all reporting. -/
def mayOmit (c : Context) (item : PhaseInItem) : Prop :=
  20250101 ≤ c.financialYearStart ∧ 1 ≤ c.reportingYearOrdinal ∧
  c.reportingYearOrdinal ≤ amendedOmissionYears c item

/-- Any permission in this version entails Article 2's application-date condition. -/
theorem omission_requires_application_date (c : Context) (item : PhaseInItem)
    (h : mayOmit c item) : 20250101 ≤ c.financialYearStart := h.1

/-- Selected paragraph 17 fallback disclosures, supplied as documentary attestations.
(a) topics/materiality, (b) targets/progress and science basis for biodiversity,
(c) policies, (d) actions/results, (e) relevant metrics. -/
structure SummaryEvidence where
  materialityConclusionDisclosed : Bool
  topicsAndBusinessModelInteraction : Bool
  targetsProgressAndBiodiversityScienceBasis : Bool
  policiesDescribed : Bool
  actionsAndResultsDescribed : Bool
  relevantMetricsDisclosed : Bool
  deriving DecidableEq, Repr

/-- Paragraph 17: the materiality conclusion remains mandatory even when the
whole-topic phase-in is used; material topics additionally require summaries. -/
def summaryRequired (topicMaterial : Bool) (s : SummaryEvidence) : Prop :=
  s.materialityConclusionDisclosed = true ∧
  (topicMaterial = true →
    s.topicsAndBusinessModelInteraction = true ∧
    s.targetsProgressAndBiodiversityScienceBasis = true ∧
    s.policiesDescribed = true ∧ s.actionsAndResultsDescribed = true ∧
    s.relevantMetricsDisclosed = true)

/-- Whole-standard rows for which amended paragraph 17 applies. -/
def wholeTopic : PhaseInItem → Bool
  | .ownWorkforceAll | .biodiversityAll | .valueChainWorkersAll | .communitiesAll
  | .consumersAll => true
  | _ => false

/-- Exercising a whole-topic omission must not erase paragraph 17 reporting. -/
def selectedPhaseInObligations (c : Context) (item : PhaseInItem)
    (usesOmission topicMaterial : Bool) (s : SummaryEvidence) : Prop :=
  usesOmission = true → mayOmit c item ∧
    (wholeTopic item = true → summaryRequired topicMaterial s)

/-- Illustrative first-wave entity over 750 employees, third reporting year. -/
def sampleLarge : Context := ⟨900, true, 3, 20260101⟩

/-- Illustrative non-first-wave entity at the threshold, second reporting year. -/
def sampleSmall : Context := ⟨750, false, 2, 20260101⟩

example : amendedOmissionYears sampleLarge .biodiversityAll = 3 := by decide
example : mayOmit sampleLarge .biodiversityAll := by unfold mayOmit amendedOmissionYears; decide
example : ¬ mayOmit sampleLarge .scope3AndTotal := by unfold mayOmit amendedOmissionYears; decide
example : mayOmit sampleSmall .valueChainWorkersAll := by unfold mayOmit amendedOmissionYears; decide
example : ¬ mayOmit sampleSmall .ownWorkforceAll := by unfold mayOmit amendedOmissionYears; decide
example : baseOmissionYears 900 .biodiversityAll = 0 := by decide


/-- Date-keyed selection preserves base and M1 as separate texts. It does not decide cohort eligibility. -/
def textVersionForFinancialYear (financialYearStart : Nat) : String :=
  if financialYearStart < 20250101 then "base-2023" else "amendment-2025-1416"

/-- Last day before Article 2's start remains on the base text. -/
example : textVersionForFinancialYear 20241231 = "base-2023" := by decide
/-- First financial-year start at the stated boundary selects the amendment text. -/
example : textVersionForFinancialYear 20250101 = "amendment-2025-1416" := by decide
/-- Separate eligibility check: a pre-boundary period cannot use M1 omission relief. -/
example : ¬ mayOmit ({ averageEmployees := 500, firstWaveArticle5a := true, reportingYearOrdinal := 1, financialYearStart := 20241231 } : Context) .ownWorkforceAll := by
  unfold mayOmit amendedOmissionYears
  decide
/-- At the first applicable date, a first-wave entity may use the first of three years. -/
example : mayOmit ({ averageEmployees := 500, firstWaveArticle5a := true, reportingYearOrdinal := 1, financialYearStart := 20250101 } : Context) .ownWorkforceAll := by
  unfold mayOmit amendedOmissionYears
  decide
/-- The final permitted transition year remains included; the following year is excluded. -/
example : mayOmit ({ averageEmployees := 500, firstWaveArticle5a := true, reportingYearOrdinal := 3, financialYearStart := 20250101 } : Context) .ownWorkforceAll := by
  unfold mayOmit amendedOmissionYears
  decide
example : ¬ mayOmit ({ averageEmployees := 500, firstWaveArticle5a := true, reportingYearOrdinal := 4, financialYearStart := 20250101 } : Context) .ownWorkforceAll := by
  unfold mayOmit amendedOmissionYears
  decide


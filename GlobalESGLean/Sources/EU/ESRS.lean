import GlobalESGLean.Basic

/-!
# European Sustainability Reporting Standards: stable core

Source: `official_sources/europe/EU/ESRS-2023-2772.html`, SHA-256 af5f58ef64de.
CELEX 32023R2772, Commission Delegated Regulation (EU) 2023/2772 of 31 July
2023, European Commission, EU/EEA, environmental/social/governance dimensions.
IMPORTANT: the assigned HTML is a head-only EUR-Lex capture without operative text.
The provisions below were read in the accompanying consolidated reference
`official_sources/europe/EU/history/ESRS_consolidated_2025-01-01_en.pdf`
(SHA-256 a98a3351d1ba), explicitly marked B (base text). This is NOT a claim that
the HTML contains those provisions. The consolidation includes amendment M1
2025/1416 despite its 01.01.2025 header; phase-in rules are therefore kept separately
in ESRSAmendment2025, never silently treated as the original 2023 timetable.

Bounded model: materiality judgments and documentary evidence are supplied inputs,
not independently established facts; integer emissions are whole tCO₂e, revenues
whole EUR. This does not certify compliance with the full standards.
-/
namespace GlobalESGLean.Sources.EU.ESRS

/-- The ten topical ESRS, alongside the two cross-cutting standards described separately. -/
inductive Topic where
  | climate | pollution | water | biodiversity | circularEconomy
  | ownWorkforce | valueChainWorkers | communities | consumers | businessConduct
  deriving DecidableEq, Repr

/-- Human-assessed materiality dimensions; ESRS 1 paragraphs 28 and 37–51. -/
structure Materiality where
  impact : Bool
  financial : Bool
  deriving DecidableEq, Repr

/-- ESRS double materiality is OR, not AND (ESRS 1 paragraph 28). -/
def material (m : Materiality) : Prop := m.impact = true ∨ m.financial = true

/-- Executable counterpart to the materiality predicate. -/
def materialCheck (m : Materiality) : Bool := m.impact || m.financial

/-- Impact materiality alone is sufficient even if there is no financial materiality. -/
theorem impact_sufficient (m : Materiality) (h : m.impact = true) : material m := Or.inl h

/-- Financial materiality alone is sufficient. -/
theorem financial_sufficient (m : Materiality) (h : m.financial = true) : material m := Or.inr h

/-- Selected general-report evidence; ESRS 1 paragraphs 29, 32, 33 and 35.
No numerical severity cutoff is imposed by this model. -/
structure DisclosureEvidence where
  generalESRS2 : Bool
  topicalIRO1 : Bool
  climateNonmaterialExplanation : Bool
  forwardLookingClimateAnalysis : Bool
  materialPoliciesActionsTargetsOrAbsence : Bool
  omittedEULegislationDatapointsMarkedNotMaterial : Bool
  deriving DecidableEq, Repr

/-- Mandatory general disclosures do not depend on the topical materiality outcome;
phase-ins, undertaking scope and applicable reporting year remain external inputs. -/
def generalObligations (e : DisclosureEvidence) : Prop :=
  e.generalESRS2 = true ∧ e.topicalIRO1 = true

/-- If all climate disclosures are omitted for non-materiality, paragraph 32 requires
both a detailed explanation and a forward-looking analysis. -/
def climateOmissionAllowed (m : Materiality) (e : DisclosureEvidence) : Prop :=
  ¬ material m ∧ e.climateNonmaterialExplanation = true ∧
  e.forwardLookingClimateAnalysis = true

/-- A selected disclosure gate, not an exhaustive test of datapoint-level materiality. -/
def selectedDisclosureObligations (m : Materiality) (e : DisclosureEvidence) : Prop :=
  generalObligations e ∧
  (material m → e.materialPoliciesActionsTargetsOrAbsence = true) ∧
  e.omittedEULegislationDatapointsMarkedNotMaterial = true

/-- Passing the selected gate entails the unconditional ESRS 2 disclosures. -/
theorem selected_implies_general (m : Materiality) (e : DisclosureEvidence)
    (h : selectedDisclosureObligations m e) : generalObligations e := h.1

/-- E1-6 paragraphs 44–55: gross emissions in integer tCO₂e and net revenue in EUR.
Gross figures must not be netted against credits or removals (AR43/45/46).
Scope 3 significance and organizational boundaries are audited outside this record. -/
structure GHGInventory where
  scope1 : Nat
  scope2Location : Nat
  scope2Market : Nat
  scope3 : Nat
  netRevenueEUR : Nat
  deriving DecidableEq, Repr

/-- E1-6 paragraph 52 location-based total; no credit subtraction is performed. -/
def totalLocation (g : GHGInventory) : Nat := g.scope1 + g.scope2Location + g.scope3

/-- E1-6 paragraph 52 market-based total, kept distinct from the location total. -/
def totalMarket (g : GHGInventory) : Nat := g.scope1 + g.scope2Market + g.scope3

/-- E1-6 paragraph 53 intensity scaled by 1,000,000 (tCO₂e per million EUR),
with intentional floor division. Zero revenue is explicit, not silently zero intensity. -/
def locationIntensityPerMillion (g : GHGInventory) : Option Nat :=
  if g.netRevenueEUR = 0 then none else some (totalLocation g * 1000000 / g.netRevenueEUR)

/-- Reported totals agree with the two required underlying Scope 2 methods. -/
def totalsConsistent (g : GHGInventory) (location market : Nat) : Prop :=
  location = totalLocation g ∧ market = totalMarket g

/-- The calculated pair always satisfies the total reconciliation. -/
theorem calculated_totals_consistent (g : GHGInventory) :
    totalsConsistent g (totalLocation g) (totalMarket g) := ⟨rfl, rfl⟩

/-- Selected E1 calculation attestations, not authentication of emission factors. -/
structure GHGEvidence where
  bothScope2Methods : Bool
  biogenicCO2Separate : Bool
  noCreditsOrRemovalsNetted : Bool
  significantScope3CategoriesDisclosed : Bool
  revenueReconciledToFinancialStatements : Bool
  deriving DecidableEq, Repr

/-- E1 selected evidence gate conditional on E1-6 being applicable and not phased out. -/
def ghgEvidenceCheck (e : GHGEvidence) : Bool :=
  e.bothScope2Methods && e.biogenicCO2Separate && e.noCreditsOrRemovalsNetted &&
  e.significantScope3CategoriesDisclosed && e.revenueReconciledToFinancialStatements

/-- Purely illustrative inventory, not an issuer disclosure. -/
def sampleInventory : GHGInventory := ⟨100, 200, 150, 700, 2000000⟩

/-- Purely illustrative matter material only through its impact dimension. -/
def sampleMateriality : Materiality := ⟨true, false⟩

example : material sampleMateriality := by unfold material; decide
example : totalLocation sampleInventory = 1000 := by decide
example : totalMarket sampleInventory = 950 := by decide
example : locationIntensityPerMillion sampleInventory = some 500 := by decide
example : locationIntensityPerMillion { sampleInventory with netRevenueEUR := 0 } = none := by decide


/-- Base text identifier used before the quick-fix amendment's Article 2 date. -/
def baseTextVersion : String := "base-2023"
/-- Historical scope only: the unamended regulation governs starts before 2025-01-01. -/
def baseTextForFinancialYear (financialYearStart : Nat) : Bool := financialYearStart < 20250101
example : baseTextForFinancialYear 20241231 = true := by decide
example : baseTextForFinancialYear 20250101 = false := by decide


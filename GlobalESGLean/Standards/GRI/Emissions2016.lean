import GlobalESGLean.Shared.TextEvidence
import GlobalESGLean.GRI305Demo
import GlobalESGLean.Standards.GHGProtocol.Scope2

/-!
# GRI 305: Emissions 2016 — historical, documentary complement
Source: official_sources/global/GRI/history/GRI_305_Emissions_2016_en.pdf
SHA256: fd6c10b99940. Issuer: GSSB/GRI. Jurisdiction: global.
ESG dimensions: environmental, governance. Effective 1 July 2018.
Companion translation: official_sources/global/GRI/history/GRI_305_Emissions_2016_zh.pdf,
SHA256: 0f2327658599; no separate full formalization is created for that translation.
The archived files carry a notice that requirement 1.2 and 305-1–305-5 have been
superseded by GRI 102: Climate Change 2025; 305-6/305-7 are retained distinctly.
Complements GlobalESGLean.GRI305Demo with gross boundaries, separate biogenic CO₂,
conditional dual reporting, intensity scope selection, reductions excluding offsets,
and ODS/air pollutants. Unlike the demo, target achievement and a combined total
are NOT asserted to be GRI compliance requirements. All quantities are integers.
-/
namespace GlobalESGLean.Standards.GRI.Emissions2016

/-- Historical identity remains fixed when later climate disclosures are amended. -/
def versionTag : String := "GRI-305-2016-historical"

/-- Documentary complement to the existing demo, not a duplicated inventory. -/
structure Evidence where
  grossExcludesTrades : Bool
  biogenicCO2Separate : Bool
  factorsAndGWPSource : Bool
  consolidationDisclosed : Bool
  methodologiesDisclosed : Bool
  scope3CategoriesDisclosed : Bool
  baseYearApplicable : Bool
  baseYearAndRecalculationsDisclosed : Bool
  contractualMarket : Bool
  locationScope2 : Nat
  marketScope2 : Option Nat
  deriving Repr

/-- Selected 305-1–305-3 requirements; historical recommendations are not promoted to mandates. -/
def InventoryRequirements (e : Evidence) : Prop :=
  e.grossExcludesTrades = true ∧ e.biogenicCO2Separate = true ∧
  e.factorsAndGWPSource = true ∧ e.consolidationDisclosed = true ∧
  e.methodologiesDisclosed = true ∧ e.scope3CategoriesDisclosed = true ∧
  (e.baseYearApplicable = true → e.baseYearAndRecalculationsDisclosed = true) ∧
  (e.contractualMarket = true → e.marketScope2.isSome = true)

/-- 305-4 ratio data: numerator scopes and denominator definition must be disclosed. -/
structure Intensity where
  numeratorTCO2e : Nat
  denominator : Nat
  denominatorDescription : String
  scope1Included : Bool
  scope2Included : Bool
  scope3Included : Bool
  gasesDisclosed : Bool
  deriving Repr

/-- Safe integer quotient; zero denominators produce no ratio. -/
def ratio (i : Intensity) : Option Nat :=
  if i.denominator = 0 then none else some (i.numeratorTCO2e / i.denominator)

def textHasContent (s : String) : Bool := GlobalESGLean.Shared.hasEvidenceContent s

/-- Selected ratio compilation obligations; Scope 3 ratios are reported separately. -/
def IntensityRequirements (i : Intensity) : Prop :=
  0 < i.denominator ∧ textHasContent i.denominatorDescription = true ∧ i.gasesDisclosed = true ∧
  (i.scope1Included = true ∨ i.scope2Included = true ∨ i.scope3Included = true) ∧
  (i.scope3Included = true → i.scope1Included = false ∧ i.scope2Included = false)

/-- 305-5 project reductions exclude offsets and disclose gases, baseline and scopes. -/
structure Reduction where
  reductionTCO2e : Nat
  excludesOffsets : Bool
  baselineAndScopesDisclosed : Bool
  gasesAndMethodDisclosed : Bool
  deriving Repr

/-- ODS are tonnes CFC-11 equivalent; air pollutants are kg, not CO₂ equivalents.
305-6 requires production/import/export information; 305-7 lists significant pollutants. -/
structure OtherAirEmissions where
  odsProduced : Nat
  odsImported : Nat
  odsExported : Nat
  noxKg : Nat
  soxKg : Nat
  persistentOrganicKg : Nat
  volatileOrganicKg : Nat
  hazardousAirKg : Nat
  particulateKg : Nat
  otherSignificantKg : Nat
  methodsAndFactorsDisclosed : Bool
  deriving Repr

/-- Gross demo figures are reusable without adopting the demo's compliance label. -/
def demoScope12 : Nat :=
  GlobalESGLean.GRI305.compliant2024.scope1TCO2e +
  GlobalESGLean.GRI305.compliant2024.scope2TCO2e

/-- Illustrative intensity over the reused demo's Scope 1+2, not a mandatory revenue denominator. -/
def sampleIntensity : Intensity := ⟨demoScope12, 50, "revenue millions", true, true, false, true⟩

/-- The illustrative ratio is four tonnes per monetary million. -/
theorem sample_ratio : ratio sampleIntensity = some 4 := by decide

/-- Explicitly prevents totalized natural-number division at zero. -/
theorem zero_denominator (i : Intensity) (h : i.denominator = 0) : ratio i = none := by
  simp [ratio, h]

example : textHasContent "\u00a0\u3000" = false := by decide
example : textHasContent "denominator" = true := by decide
example : ¬ IntensityRequirements { sampleIntensity with denominatorDescription := "\u00a0" } := by
  simp [IntensityRequirements, textHasContent, GlobalESGLean.Shared.hasEvidenceContent, GlobalESGLean.Shared.isEvidenceWhitespace]

end GlobalESGLean.Standards.GRI.Emissions2016

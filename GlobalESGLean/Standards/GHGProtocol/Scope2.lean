import GlobalESGLean.Standards.GHGProtocol.Corporate

/-!
# GHG Protocol Scope 2 Guidance (2015)
Source: official_sources/global/GHG_Protocol/GHG_Protocol_Scope_2_Guidance.pdf
SHA256: 3fd61d3eeaf3. Issuers: WRI/WBCSD. Jurisdiction: global.
ESG dimensions: environmental, governance. Selected chapters 5–7, Tables 6.2–6.3
and 7.1. Generation-only factors in kgCO₂e/MWh give integer kgCO₂e.
Quality evidence is attested; temporal proximity is not replaced by an invented
hourly-matching mandate. Location and market totals are alternatives, never summed.
-/
namespace GlobalESGLean.Standards.GHGProtocol.Scope2

/-- Energy forms included when purchased/acquired and consumed. -/
inductive Energy where
  | electricity | steam | heat | cooling
  deriving DecidableEq, Repr

/-- Separate Scope 2 accounting methods. -/
inductive Method where
  | locationBased | marketBased
  deriving DecidableEq, Repr

/-- Selected Table 7.1 criteria, including conditional supplier/direct-purchase rules. -/
structure Instrument where
  conveysGenerationRate : Bool
  exclusiveClaim : Bool
  retiredForReporter : Bool
  temporalProximity : Bool
  sameMarket : Bool
  supplierSpecific : Bool
  deliveredAndResidualAdjusted : Bool
  directOrOnsite : Bool
  exclusivelyTransferred : Bool
  residualMixAvailable : Bool
  residualAbsenceDisclosed : Bool
  factorKgPerMWh : Nat
  deriving Repr

/-- All five universal criteria and the applicable conditional criteria. -/
def Qualifies (i : Instrument) : Prop :=
  i.conveysGenerationRate = true ∧ i.exclusiveClaim = true ∧
  i.retiredForReporter = true ∧ i.temporalProximity = true ∧ i.sameMarket = true ∧
  (i.supplierSpecific = true → i.deliveredAndResidualAdjusted = true) ∧
  (i.directOrOnsite = true → i.exclusivelyTransferred = true) ∧
  (i.residualMixAvailable = true ∨ i.residualAbsenceDisclosed = true)

instance (i : Instrument) : Decidable (Qualifies i) := inferInstanceAs (Decidable (_ ∧ _))

/-- Purchased MWh and generation-only grid/residual factors; no upstream losses. -/
structure Consumption where
  energy : Energy
  mwh : Nat
  gridKgPerMWh : Nat
  residualKgPerMWh : Option Nat
  deriving Repr

/-- Location-based emissions from consumed energy and the selected grid factor. -/
def locationKg (c : Consumption) : Nat := c.mwh * c.gridKgPerMWh

/-- Simplified fallback hierarchy: qualifying contract, residual mix, then grid factor.
Supplier-specific factors can be supplied as qualifying instruments; source hierarchy
selection and documentary validity remain a human audit responsibility. -/
def marketFactor (c : Consumption) (i : Option Instrument) : Nat :=
  match i with
  | some k => if Qualifies k then k.factorKgPerMWh
              else c.residualKgPerMWh.getD c.gridKgPerMWh
  | none => c.residualKgPerMWh.getD c.gridKgPerMWh

/-- Market-based emissions are computed separately, not added to location-based emissions. -/
def marketKg (c : Consumption) (i : Option Instrument) : Nat := c.mwh * marketFactor c i

/-- Disclosure checklist; contractual-data markets trigger the second method. -/
structure Disclosure where
  contractualDataMarket : Bool
  locationReported : Bool
  marketReported : Bool
  methodsAndInstrumentsDisclosed : Bool
  goalMethodDisclosed : Bool
  deriving Repr

/-- Selected dual-reporting and method-disclosure requirements. -/
def ReportingRequirements (d : Disclosure) : Prop :=
  d.locationReported = true ∧
  (d.contractualDataMarket = true → d.marketReported = true) ∧
  d.methodsAndInstrumentsDisclosed = true ∧ d.goalMethodDisclosed = true

/-- Without a contract or residual mix, the market calculation falls back to grid data. -/
theorem fallback_is_location (c : Consumption) (h : c.residualKgPerMWh = none) :
    marketKg c none = locationKg c := by simp [marketKg, marketFactor, locationKg, h]

/-- Illustrative electricity demand of 10 MWh; residual factor differs from grid average. -/
def sample : Consumption := ⟨.electricity, 10, 400, some 450⟩

/-- Illustrative fallback results, in kilograms CO₂e. -/
def sampleCheck : Bool := locationKg sample == 4000 && marketKg sample none == 4500

example : sampleCheck = true := by decide

end GlobalESGLean.Standards.GHGProtocol.Scope2

import GlobalESGLean.Standards.GHGProtocol.Corporate

/-!
# Corporate Value Chain (Scope 3) Accounting and Reporting Standard (2011)
Source: official_sources/global/GHG_Protocol/GHG_Protocol_Scope_3_Standard.pdf
SHA256: c748e35216ae. Issuers: WRI/WBCSD. Jurisdiction: global.
ESG dimensions: environmental, governance. Chapters 3, 5–7, 9, 11;
Table 5.4 minimum boundaries are represented by explicit evidence, not inferred
from category names. Nonnegative integer tonnes exclude biogenic CO₂ and offsets.
Data quality is not assigned a fictitious universal pass score.
-/
namespace GlobalESGLean.Standards.GHGProtocol.Scope3

/-- The fifteen mutually identified Scope 3 reporting categories in source order. -/
inductive Category where
  | purchasedGoodsServices | capitalGoods | fuelEnergyRelated | upstreamTransport
  | waste | businessTravel | employeeCommuting | upstreamLeasedAssets
  | downstreamTransport | processingSoldProducts | useSoldProducts | endOfLife
  | downstreamLeasedAssets | franchises | investments
  deriving DecidableEq, Repr

/-- Upstream categories 1–8 versus downstream categories 9–15. -/
def upstream : Category → Bool
  | .purchasedGoodsServices | .capitalGoods | .fuelEnergyRelated | .upstreamTransport
  | .waste | .businessTravel | .employeeCommuting | .upstreamLeasedAssets => true
  | _ => false

/-- Category figures and evidence supporting minimum boundaries and exclusions. -/
structure CategoryRecord where
  category : Category
  grossTCO2e : Nat
  biogenicCO2Separate : Nat
  included : Bool
  exclusionJustification : String
  minimumBoundaryMet : Bool
  factorsAndGWPDisclosed : Bool
  allocationAndAssumptionsDisclosed : Bool
  dataQualityDisclosed : Bool
  supplierDataBasisPoints : Nat
  deriving Repr

/-- An included category needs boundary/method evidence; exclusions require explanation. -/
def CategoryRequirements (r : CategoryRecord) : Prop :=
  r.supplierDataBasisPoints ≤ 10000 ∧
  (if r.included then
    r.minimumBoundaryMet = true ∧ r.factorsAndGWPDisclosed = true ∧
    r.allocationAndAssumptionsDisclosed = true ∧ r.dataQualityDisclosed = true
   else r.exclusionJustification ≠ "")

instance (r : CategoryRecord) : Decidable (CategoryRequirements r) := by
  unfold CategoryRequirements
  infer_instance

/-- Function-indexed inventory prevents missing or duplicate category identifiers. -/
structure Inventory where
  records : Category → CategoryRecord
  categoryIdentity : ∀ c, (records c).category = c
  scope12ReportConforms : Bool
  trackingOrTarget : Bool
  baseYearChosenAndExplained : Bool
  recalculationPolicy : Bool
  significantChange : Bool
  baseYearRecalculated : Bool

/-- Selected all-category coverage and conditional base-year requirements. -/
def InventoryRequirements (i : Inventory) : Prop :=
  (∀ c, CategoryRequirements (i.records c)) ∧ i.scope12ReportConforms = true ∧
  (i.trackingOrTarget = true →
    i.baseYearChosenAndExplained = true ∧ i.recalculationPolicy = true ∧
    (i.significantChange = true → i.baseYearRecalculated = true))

/-- Activity units × scaled emission factor, flooring only after multiplication.
A positive scale is required by `ValidFactor`; physical unit compatibility is audited. -/
def activityEmissions (activity factor scale : Nat) : Nat := activity * factor / scale

/-- Scaling denominator must be positive. -/
def ValidFactor (scale : Nat) : Prop := 0 < scale

/-- Aggregates gross category tonnes, not removals, credits, or biogenic CO₂. -/
def total : List CategoryRecord → Nat
  | [] => 0
  | r :: rs => r.grossTCO2e + total rs

/-- Adding another nonnegative category record cannot reduce the aggregate. -/
theorem total_monotone (r : CategoryRecord) (rs : List CategoryRecord) :
    total rs ≤ total (r :: rs) := by
  exact Nat.le_add_left _ _

/-- Illustrative purchased-goods record, not a real inventory. -/
def sample : CategoryRecord :=
  ⟨.purchasedGoodsServices, 120, 3, true, "", true, true, true, true, 7000⟩

/-- Illustrative category arithmetic and bounded supplier-data proportion. -/
def sampleCheck : Bool := decide (CategoryRequirements sample) &&
  activityEmissions 100 1200 1000 == 120

example : sampleCheck = true := by decide

end GlobalESGLean.Standards.GHGProtocol.Scope3

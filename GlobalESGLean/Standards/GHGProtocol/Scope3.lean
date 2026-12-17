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
def hasNonWhitespace (s : String) : Bool :=
  s.toList.any fun c => c != ' ' && c != '\t' && c != '\n' && c != '\r'

/-- An included category needs boundary/method evidence; exclusions require a nonblank explanation. -/
def CategoryRequirements (r : CategoryRecord) : Prop :=
  r.supplierDataBasisPoints ≤ 10000 ∧
  (if r.included then
    r.minimumBoundaryMet = true ∧ r.factorsAndGWPDisclosed = true ∧
    r.allocationAndAssumptionsDisclosed = true ∧ r.dataQualityDisclosed = true
   else hasNonWhitespace r.exclusionJustification = true)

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
def activityEmissions (activity factor scale : Nat) : Option Nat :=
  if scale = 0 then none else some (activity * factor / scale)
/-- Backward-compatible named safe entrypoint; now shares the checked implementation. -/
def safeActivityEmissions (activity factor scale : Nat) : Option Nat :=
  activityEmissions activity factor scale
/-- Exact scaled quotient numerator/denominator before Nat truncation. -/
def exactActivityEmissions (activity factor scale : Nat) : Option (Nat × Nat) :=
  if scale = 0 then none else some (activity * factor, scale)
example : safeActivityEmissions 100 1 1000 = some 0 := by decide
example : exactActivityEmissions 100 1 1000 = some (100, 1000) := by decide
example : safeActivityEmissions 0 1 1000 = some 0 := by decide
example : safeActivityEmissions 100 1 0 = none := by decide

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

/-- All categories in source order; inventory indexing makes duplicates impossible. -/
def allCategories : List Category :=
  [.purchasedGoodsServices, .capitalGoods, .fuelEnergyRelated, .upstreamTransport,
   .waste, .businessTravel, .employeeCommuting, .upstreamLeasedAssets,
   .downstreamTransport, .processingSoldProducts, .useSoldProducts, .endOfLife,
   .downstreamLeasedAssets, .franchises, .investments]

/-- The source-order category index is duplicate-free. -/
example : allCategories.Nodup := by decide
/-- Every constructor of the Category enumeration appears in the source-order index. -/
theorem allCategories_complete (c : Category) : c ∈ allCategories := by
  cases c <;> decide


/-- Inventory-expanded records, one per category (not an arbitrary caller list). -/
def inventoryRecords (i : Inventory) : List CategoryRecord :=
  allCategories.map i.records

/-- Reportable total respects the category `included` decision; raw `total` remains unchanged. -/
def reportingTotal (i : Inventory) : Nat :=
  total ((inventoryRecords i).filter fun r => r.included)

/-- Filtering excluded categories cannot exceed the inventory's gross total. -/
theorem reportingTotal_le_inventoryGross (i : Inventory) :
    reportingTotal i ≤ total (inventoryRecords i) := by
  unfold reportingTotal
  induction inventoryRecords i with
  | nil => simp [total]
  | cons r rs ih =>
    simp only [List.filter_cons]
    split
    · simp only [total]
      exact Nat.add_le_add_left ih r.grossTCO2e
    · exact Nat.le_trans ih (Nat.le_add_left _ _)

/-- Reporting total equals gross inventory when every category is marked included. -/
theorem reportingTotal_eq_inventoryGross (i : Inventory)
    (h : ∀ c, (i.records c).included = true) :
    reportingTotal i = total (inventoryRecords i) := by
  unfold reportingTotal inventoryRecords
  have hf : (allCategories.map i.records).filter (fun r => r.included) = allCategories.map i.records := by
    apply List.filter_eq_self.mpr
    intro r hr
    obtain ⟨c, hc, hrEq⟩ := List.mem_map.mp hr
    subst r
    exact h c
  rw [hf]

/-- Illustrative purchased-goods record, not a real inventory. -/
def sample : CategoryRecord :=
  ⟨.purchasedGoodsServices, 120, 3, true, "", true, true, true, true, 7000⟩

/-- Illustrative category arithmetic and bounded supplier-data proportion. -/
def sampleCheck : Bool := decide (CategoryRequirements sample) &&
  activityEmissions 100 1200 1000 == some 120

example : sampleCheck = true := by decide
example : hasNonWhitespace " \t\n\r" = false := by decide
example : ¬ CategoryRequirements { sample with included := false, exclusionJustification := " \t\n" } := by decide

end GlobalESGLean.Standards.GHGProtocol.Scope3

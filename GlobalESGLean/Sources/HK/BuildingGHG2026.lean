import GlobalESGLean.Basic

/-!
Source: `official_sources/asia-pacific/HK/HK_GHG_Buildings_Accounting_Guidelines_2026.pdf`.
SHA-256 `36888642f6f0`; Environment and Ecology Bureau / Electrical and Mechanical Services Department, 2026 edition.
Hong Kong; environmental/building operations. Voluntary accounting guide, simplified integer model.
-/
namespace GlobalESGLean.Sources.HK.BuildingGHG2026

/-- Building inventory, all emission quantities in integer tCO₂e. -/
structure BuildingInventory where
  scope1 : Nat
  scope2 : Nat
  floorAreaM2 : Nat
  deriving DecidableEq, Repr
/-- Combined operational emissions. -/
def totalEmissions (i : BuildingInventory) : Nat := i.scope1 + i.scope2
/-- Whether intensity can be computed with a positive floor-area denominator. -/
def hasValidArea (i : BuildingInventory) : Prop := 0 < i.floorAreaM2
/-- Integer quotient in tCO₂e per square metre; truncation is intentional. -/
def intensityPerM2 (i : BuildingInventory) : Nat := totalEmissions i / i.floorAreaM2
/-- Safe intensity avoids interpreting division by zero. -/
def safeIntensity (i : BuildingInventory) : Option Nat := if i.floorAreaM2 = 0 then none else some (intensityPerM2 i)
/-- Synthetic building inventory for illustration, not an actual facility. -/
def sample : BuildingInventory := ⟨40, 60, 1000⟩
/-- The illustrative intensity is 0 after integer truncation. -/
theorem sample_intensity : safeIntensity sample = some 0 := by decide
/-- GHG factors, boundary selection, and factors' applicable editions need documentary validation. -/
def auditItems : List String := ["physical and organizational boundaries", "factor source and factor year", "electricity consumption and renewable attributes", "avoid double counting and verify units"]

end GlobalESGLean.Sources.HK.BuildingGHG2026

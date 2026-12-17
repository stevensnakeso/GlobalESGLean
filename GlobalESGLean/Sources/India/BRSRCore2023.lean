import GlobalESGLean.Basic

/-!
# SEBI BRSR Core Circular 2023 (India)

Provenance: `official_sources/asia-pacific/IN/India_SEBI_BRSR_Core_Circular_2023.pdf`
(SHA-256 first 12: `f9f437f1d4a9`; HTML mirror `20cd41ebbdf2`). Introduces
phased assurance and nine quantitative ESG attributes. Bounded model; cross-
reference `IndiaBRSRFormalization` for the fuller Core formalization.
-/

namespace GlobalESGLean.Sources.India.BRSRCore2023

/-- Reporting phase; assurance is required in later phases. -/
inductive Phase where
  | voluntary
  | fy2023_24
  | fy2024_25
  | fy2025_26
  deriving DecidableEq, Repr

/-- Core metrics in bounded integer units. -/
structure Metrics where
  scope1 : Nat
  scope2 : Nat
  energy : Nat
  renewable : Nat
  -- Revenue is INR (not INR crore); intensity therefore has denominator INR.
  revenue : Nat
  deriving DecidableEq, Repr

/-- Renewable energy and emissions are bounded by totals; revenue must be positive for intensity. -/
def numeric (m : Metrics) : Prop := m.renewable ≤ m.energy ∧ 0 < m.revenue

/-- Scope 1+2 intensity with truncating Nat division. -/
def intensity (m : Metrics) : Nat := (m.scope1 + m.scope2) / m.revenue
/-- Safe integer intensity distinguishes invalid zero revenue from actual zero emissions. -/
def safeIntensity (m : Metrics) : Option Nat :=
  if m.revenue = 0 then none else some (intensity m)
/-- Exact intensity ratio; a pair encodes numerator tCO₂e over revenue INR. -/
def exactIntensity (m : Metrics) : Option (Nat × Nat) :=
  if m.revenue = 0 then none else some (m.scope1 + m.scope2, m.revenue)
/-- Illustrative metrics. -/
example : intensity { scope1 := 100, scope2 := 300, energy := 1000, renewable := 400, revenue := 100 } = 4 := by decide
example : safeIntensity { scope1 := 100, scope2 := 0, energy := 1000, renewable := 400, revenue := 1000 } = some 0 := by decide
example : exactIntensity { scope1 := 100, scope2 := 0, energy := 1000, renewable := 400, revenue := 1000 } = some (100, 1000) := by decide
example : safeIntensity { scope1 := 0, scope2 := 0, energy := 0, renewable := 0, revenue := 0 } = none := by decide

end GlobalESGLean.Sources.India.BRSRCore2023
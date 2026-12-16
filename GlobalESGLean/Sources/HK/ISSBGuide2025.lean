import GlobalESGLean.Basic

/-!
Source: `official_sources/asia-pacific/HK/HKEX_ESG_Code_ISSB_Implementation_Guide_2025_en.pdf`.
SHA-256 `60899ec71fc6`; HKEX, September 2025; Hong Kong; environmental, social, governance and ISSB alignment.
This model preserves equivalence mapping and applicability dates as simplified attestations.
Chinese (Traditional) mirror `official_sources/asia-pacific/HK/HKEX_ESG_Code_ISSB_Implementation_Guide.pdf` (SHA256 fd22ed23d14c, dated 2025-09) is represented by this English module; unique Chinese-only wording is not systematically compared (comparison pending).
-/
namespace GlobalESGLean.Sources.HK.ISSBGuide2025

/-- Current or expected ISSB/HK standards implementation cohort. -/
inductive EntityType where | listedLargeCap | listedOther | largePAE deriving DecidableEq, Repr
/-- Issuer alignment evidence. -/
structure Alignment where
  entity : EntityType
  yearStart : Nat
  usesISSBS1 : Bool
  usesISSBS2 : Bool
  coversESGCodeRequirements : Bool
  deriving DecidableEq, Repr
/-- The guide's stated listed climate rule baseline is 2025 onward. -/
def listedClimateStart (a : Alignment) : Prop := 2025 ≤ a.yearStart ∧ (a.entity = .listedLargeCap ∨ a.entity = .listedOther)
/-- An ISSB-prepared report is represented as equivalent only when ESG Code coverage is attested. -/
def equivalentCoverage (a : Alignment) : Bool := a.usesISSBS1 && a.usesISSBS2 && a.coversESGCodeRequirements
/-- Expected large PAE full adoption horizon, recorded as a roadmap expectation. -/
def largePAEHorizon (a : Alignment) : Prop := a.entity = .largePAE → 2028 ≤ a.yearStart
/-- Illustrative ISSB-aligned listed company. -/
def sample : Alignment := ⟨.listedLargeCap, 2026, true, true, true⟩
/-- Sample records equivalent coverage. -/
theorem sample_coverage : equivalentCoverage sample = true := by decide
/-- Dates for PAEs express roadmap expectations, not a self-executing legal mandate. -/
def note : String := "HKEX mapping does not remove the requirement to cover each applicable Code disclosure."

end GlobalESGLean.Sources.HK.ISSBGuide2025

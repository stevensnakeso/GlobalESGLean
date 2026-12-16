import GlobalESGLean.Basic

/-!
Source: `official_sources/asia-pacific/HK/HKICPA_HKFRS_SDS_Update_319_2024.pdf`.
SHA-256 `1dc148c048eb`; HKICPA Update 319, issued 12 December 2024; Hong Kong; sustainability and climate disclosure.
Formalizes issuance, alignment and effective date only; effective date alone does not impose mandatory adoption.
-/
namespace GlobalESGLean.Sources.HK.HKFRSSDS2024

/-- Standard described by HKICPA Update 319. -/
inductive Standard where | hkfrsS1 | hkfrsS2 deriving DecidableEq, Repr
/-- Update facts recorded as explicit metadata. -/
structure StandardIssue where
  issueYear : Nat
  issueMonth : Nat
  effectiveYear : Nat
  effectiveMonth : Nat
  alignedWithISSB : Bool
  deriving DecidableEq, Repr
/-- The issued HKFRS standards are aligned with corresponding ISSB standards. -/
def alignmentAttested (s : StandardIssue) : Prop := s.alignedWithISSB = true
/-- Annual reporting periods beginning on or after 1 August 2025 meet the stated effective-date threshold. -/
def effectiveFrom (year month : Nat) : Prop := 2025 < year ∨ (year = 2025 ∧ 8 ≤ month)
/-- Issue 319 metadata (December 2024 issue; 1 August 2025 effective date). -/
def update319 : StandardIssue := ⟨2024, 12, 2025, 8, true⟩
/-- The stated annual-period threshold includes August 2025. -/
theorem august_2025_effective : effectiveFrom 2025 8 := by simp [effectiveFrom]
/-- Effective date does not itself encode regulator adoption/make the standard mandatory. -/
def applicabilityCaveat : String := "Regulator adoption determines applicability; effective date is not a mandate by itself."

end GlobalESGLean.Sources.HK.HKFRSSDS2024

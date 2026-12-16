import GlobalESGLean.Basic

/-!
Source: `official_sources/asia-pacific/HK/HKEX_Climate_Disclosure_Consultation_Conclusions_2024.pdf`.
SHA-256 `0ef4534aeb01`; HKEX April 2024 consultation conclusions, Hong Kong; climate/environmental and governance.
Historical decision record for adopted amendments and phase-ins, not a replacement for operative Appendix C2.
-/
namespace GlobalESGLean.Sources.HK.ClimateConsultation2024

/-- Issuer class retained in the 2024 adoption-phase abstraction. -/
inductive IssuerClass where
  | largeCap
  | other
  deriving DecidableEq, Repr

/-- Adopted climate phase facts for a reporting year. -/
structure AdoptedPhase where
  yearStart : Nat
  issuer : IssuerClass
  scope1Required : Bool
  scope2Required : Bool
  deriving DecidableEq, Repr

/-- The adopted Scope 1/2 baseline in this model is 2025 onward. -/
def scope12PhaseApplies (p : AdoptedPhase) : Prop :=
  2025 ≤ p.yearStart ∧ p.scope1Required = true ∧ p.scope2Required = true

/-- Large-cap mandatory new climate requirements begin with financial years starting in 2026. -/
def largeCapPhaseApplies (p : AdoptedPhase) : Prop := p.issuer = .largeCap ∧ 2026 ≤ p.yearStart

/-- Synthetic adopted phase for a large-cap issuer; not issuer data. -/
def illustrativePhase : AdoptedPhase := ⟨2026, .largeCap, true, true⟩

/-- The illustrative phase satisfies its Scope 1/2 condition. -/
theorem illustrative_scope12 : scope12PhaseApplies illustrativePhase := by unfold scope12PhaseApplies; decide

/-- Preserve 2024 adoption history separately from later/current rulebook amendments. -/
def versionNote : String := "April 2024 consultation conclusions; verify later amendments against current Appendix C2."

end GlobalESGLean.Sources.HK.ClimateConsultation2024

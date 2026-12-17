import GlobalESGLean.Basic

/-!
Source: `official_sources/asia-pacific/HK/history/HKEX_Appendix_C2_2023-12-31_to_2024-12-31_en.html`.
SHA-256 `002c1e17d52d`; HKEX Appendix C2 historical snapshot through 31 December 2024; Hong Kong; environmental, social, governance.
Historical version is intentionally not overwritten by current Code formalization. The matching Chinese snapshot `history/HKEX_Appendix_C2_2023-12-31_to_2024-12-31_zh.html` is represented here without separate formalization; structural comparison on 2026-12-16 was inconclusive (HTML markup confounds token extraction).
-/
namespace GlobalESGLean.Sources.HK.AppendixC2History2024

/-- Snapshot interval for the prior Appendix C2 text. -/
def snapshotStart : Nat := 2023
/-- Snapshot terminal date as a calendar year. -/
def snapshotEnd : Nat := 2024
/-- Historical policy entry, with its status retained. -/
structure HistoricalRequirement where
  effectiveYear : Nat
  complyOrExplain : Bool
  topic : String
  deriving Repr
/-- A historical item is retained with effective year and modality. -/
def retained (r : HistoricalRequirement) : Prop := 2023 ≤ r.effectiveYear ∧ r.effectiveYear ≤ snapshotEnd
/-- This file is a versioned predecessor record, not necessarily current operative text. -/
def versionNote : String := "2023-12-31 to 2024-12-31 historical English Appendix C2 snapshot."
/-- Historical version dates lie in the recorded interval. -/
theorem snapshot_bounds : snapshotStart ≤ snapshotEnd := by decide


/-- Synthetic key used only to demonstrate cross-period linkage, not real issuer data. -/
def syntheticIssuer : String := "synthetic-HK-issuer-01"


import GlobalESGLean.Basic

/-!
Source: `official_sources/asia-pacific/HK/history/HKEX_ESG_Review_2019_Consultation_Conclusions_en.pdf`.
SHA-256 `56e2939804ac`; HKEX consultation conclusions, December 2019; Hong Kong; environmental, social and governance.
Versioned historical decision record; it must not be silently equated with current Appendix C2. Chinese mirror `official_sources/asia-pacific/HK/history/HKEX_ESG_Review_2019_Consultation_Conclusions_zh.pdf` (SHA256 746d0b91d1f2) is represented by this English module; structural comparison on 2026-12-16 (same 78 pages, sampled appendix/Listing Rule identifiers match) found no unique normative content at headline level (not a sentence-level translation audit).
-/
namespace GlobalESGLean.Sources.HK.ESGReview2019

/-- Historical review decision metadata. -/
structure Decision where
  year : Nat
  annualReporting : Bool
  boardStatement : Bool
  deriving DecidableEq, Repr
/-- The 2019 package is represented as linking annual ESG reporting and board-level responsibility. -/
def keyFeaturesRecorded (d : Decision) : Bool := d.annualReporting && d.boardStatement
/-- Synthetic record of historical features. -/
def reviewConclusion : Decision := ⟨2019, true, true⟩
/-- Both feature flags are recorded. -/
theorem review_features : keyFeaturesRecorded reviewConclusion = true := by decide
/-- Historical sequence preserved: 2015 review, 2019 review, then 2024 climate amendments/current Code. -/
def versionNote : String := "Historical consultation conclusions; later amendments govern subsequent reporting periods."

end GlobalESGLean.Sources.HK.ESGReview2019

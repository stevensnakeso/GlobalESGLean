import GlobalESGLean.Basic

/-!
# SEBI BRSR Circular and Format 2021 (India)

Provenance: `official_sources/asia-pacific/IN/India_SEBI_BRSR_Circular_2021.pdf`
(SHA-256 first 12: `573d7f29c75b`) and
`official_sources/asia-pacific/IN/India_SEBI_BRSR_Format_2021.pdf`
(SHA-256 first 12: `056f2e33aed0`), issued 10 May 2021. Normative applicability
and essential/leadership indicators; the format covers nine NGRBC principles.
Cross-reference `IndiaBRSRFormalization` for Core arithmetic.
-/

namespace GlobalESGLean.Sources.India.BRSR2021

/-- Edition tag distinguishes voluntary FY21-22 from mandatory FY22-23. -/
inductive Edition where
  | circular
  | format
  deriving DecidableEq, Repr

/-- Listed entity metrics used for applicability. -/
structure Report where
  edition : Edition
  marketCapRank : Nat
  essentialReported : Bool
  leadershipReported : Bool
  deriving DecidableEq, Repr

/-- Mandatory filing applies to top 1000 entities from FY 2022-23. -/
def mandatory (r : Report) : Prop := r.marketCapRank ≤ 1000

/-- Essential indicators are mandatory; leadership indicators are voluntary. -/
def valid (r : Report) : Prop := mandatory r → r.essentialReported = true

/-- Illustrative listed entity. -/
example : valid { edition := .circular, marketCapRank := 500, essentialReported := true, leadershipReported := false } := by
  unfold valid mandatory
  exact fun _ => rfl

end GlobalESGLean.Sources.India.BRSR2021
import GlobalESGLean.Basic

/-!
# SEBI BRSR Circular and Format 2021 (India)

Provenance: `official_sources/asia-pacific/IN/India_SEBI_BRSR_Circular_2021.pdf`
(SHA-256 first 12: `573d7f29c75b`) and
`official_sources/asia-pacific/IN/India_SEBI_BRSR_Format_2021.pdf`
(SHA-256 first 12: `056f2e33aed0`), issued 10 May 2021. Normative applicability
and essential/leadership indicators; the format covers nine NGRBC principles.
Cross-reference `IndiaBRSRFormalization` for Core arithmetic. In service adapters, the
internal `BRSR Core` / `2023` identifiers are rule-set labels; their selected energy
source citation is this 2021 Format, not a claim that the Format was issued in 2023.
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
  fiscalYearStart : Nat
  marketCapRank : Nat
  essentialReported : Bool
  leadershipReported : Bool
  deriving DecidableEq, Repr

/-- Mandatory filing applies to the top 1000 listed entities by market
    capitalization from FY 2022-23; FY 2021-22 was voluntary. -/
def mandatory (r : Report) : Prop :=
  r.marketCapRank ≤ 1000 ∧ 2022 ≤ r.fiscalYearStart

/-- Essential indicators are mandatory; leadership indicators are voluntary. -/
def valid (r : Report) : Prop := mandatory r → r.essentialReported = true

/-- Illustrative listed entity, FY 2022-23 (mandatory year). -/
example : mandatory { edition := .circular, fiscalYearStart := 2022, marketCapRank := 500, essentialReported := true, leadershipReported := false } := by
  unfold mandatory
  exact ⟨by decide, by decide⟩

/-- FY 2021-22: the same entity was not yet mandatory. -/
example : ¬ mandatory { edition := .format, fiscalYearStart := 2021, marketCapRank := 500, essentialReported := true, leadershipReported := false } := by
  unfold mandatory
  exact fun h => absurd h.2 (by decide)

example : valid { edition := .circular, fiscalYearStart := 2022, marketCapRank := 500, essentialReported := true, leadershipReported := false } := by
  unfold valid mandatory
  exact fun _ => rfl

end GlobalESGLean.Sources.India.BRSR2021
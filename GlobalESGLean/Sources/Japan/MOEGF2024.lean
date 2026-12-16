import GlobalESGLean.Basic

/-!
# Japan MOE Green Finance Guidelines — English text (filename `2024`)

Provenance: `official_sources/asia-pacific/JP/JP-MOE-GF_2024.pdf`
SHA-256 (first 12): `0df7d628ae25`. Issuer: Ministry of the Environment,
Japan. Green bonds/loans and sustainability-linked instruments. Bounded model;
distinct text from the 2022 Japanese edition (see `MOEGF2022.lean`).

Provenance note: although the mirrored filename says `2024`, the document's
own cover and revision history state the July 2022 revised edition
("Revised in July 2022", 139 pages). The filename appears to reflect the
mirror date, not the edition. Recorded here to prevent version confusion.
-/

namespace GlobalESGLean.Sources.Japan.MOEGF2024

/-- Instrument categories in the 2024 guideline edition. -/
inductive Instrument where
  | greenBond
  | sustainabilityLinkedBond
  | greenLoan
  | sustainabilityLinkedLoan
  deriving DecidableEq, Repr

/-- Core process record: use of proceeds or KPI target, reporting, and external
    review. -/
structure Framework where
  instrument : Instrument
  proceedsSpecified : Bool
  reporting : Bool
  externalReview : Bool
  deriving DecidableEq, Repr

/-- A framework is process-complete when proceeds/KPI, reporting and review are
    documented. -/
def complete (f : Framework) : Bool :=
  f.proceedsSpecified && f.reporting && f.externalReview

/-- Illustrative framework only. -/
example : complete { instrument := .greenBond, proceedsSpecified := true, reporting := true, externalReview := true } = true := by decide

end GlobalESGLean.Sources.Japan.MOEGF2024
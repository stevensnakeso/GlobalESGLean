import GlobalESGLean.Basic

/-!
# Japan MOE Green Finance Guidelines — 2022 Japanese edition

Provenance: `official_sources/asia-pacific/JP/JP-MOE-GF_2022-Japanese.pdf`
SHA-256 (first 12): `82713c82b437`. The Japanese text layer is extractable
(about 7,500 words); this bounded model captures the green bond/loan and
sustainability-linked process headings, not a translation of every detailed
criterion. This remains a distinct version from the 2024 guideline
(see `MOEGF2024.lean`).
-/

namespace GlobalESGLean.Sources.Japan.MOEGF2022

/-- Four financial instrument families represented in the 2022 guideline. -/
inductive Instrument where
  | greenBond
  | sustainabilityLinkedBond
  | greenLoan
  | sustainabilityLinkedLoan
  deriving DecidableEq, Repr

/-- Issuer process evidence used in the simplified representation. -/
structure Disclosure where
  instrument : Instrument
  projectOrKpiDefined : Bool
  reporting : Bool
  externalReview : Bool
  deriving DecidableEq, Repr

/-- A modeled framework documents its eligible project or KPI, reporting, and
    external review. -/
def complete (d : Disclosure) : Bool :=
  d.projectOrKpiDefined && d.reporting && d.externalReview

/-- The process check evaluates true for this illustrative green bond only. -/
example : complete { instrument := .greenBond, projectOrKpiDefined := true, reporting := true, externalReview := true } = true := by decide

end GlobalESGLean.Sources.Japan.MOEGF2022
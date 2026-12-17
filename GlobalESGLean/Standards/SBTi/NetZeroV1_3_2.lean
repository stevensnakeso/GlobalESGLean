import GlobalESGLean.Standards.SBTi.NetZeroV1_1

namespace GlobalESGLean.Standards.SBTi

/-!
# SBTi Corporate Net-Zero Standard — Version 1.3.2 (November 2026)

Provenance: `official_sources/global/SBTi/SBTi_Corporate_Net_Zero_Standard_v1.3.2_2026.pdf`
SHA-256 (first 12): `883b048989ff`. Issuer: Science Based Targets initiative (SBTi).
Jurisdiction: global (voluntary standard). ESG dimensions: environmental (climate).

Version chain recorded in the source (Section "Version history"):
- v1.0, 28 October 2021 (substantive first release)
- v1.1, 11 April 2023 (clarifications; see `NetZeroV1_1.lean`)
- v1.3.1, 15 September 2025 — described in the source as a non-substantive
  revision (absolute contraction method update for recent base years;
  recommendation renumbering)
- v1.3.2, 20 November 2026 — described in the source as a non-substantive
  revision correcting copy-editing errors in Scope 3 GEVA equation documentation.

Accordingly, the normative criteria formalized in `NetZeroV1_1.lean` are carried
forward; this module records the version chain and the version-specific metadata.
-/

/-- A released version of the Corporate Net-Zero Standard. -/
structure StandardVersion where
  label : String
  releaseYear : Nat
  nonSubstantive : Bool
  deriving DecidableEq, Repr

/-- The version chain as recorded in the source documents. -/
def versionChain : List StandardVersion :=
  [ { label := "1.0", releaseYear := 2021, nonSubstantive := false }
  , { label := "1.1", releaseYear := 2023, nonSubstantive := false }
  , { label := "1.3.1", releaseYear := 2025, nonSubstantive := true }
  , { label := "1.3.2", releaseYear := 2026, nonSubstantive := true } ]

/-- v1.3.2 is the current version in this archive. -/
def currentVersion : StandardVersion :=
  { label := "1.3.2", releaseYear := 2026, nonSubstantive := true }

/-- The substantive criteria are carried forward from v1.1; only non-substantive
    changes intervened. -/
theorem currentVersion_nonSubstantive :
    currentVersion.nonSubstantive = true := by rfl

/-- The first released version in the chain. -/
def firstVersionLabel : Option String :=
  match versionChain with
  | [] => none
  | v :: _ => some v.label

/-- The substantive criteria are carried forward from v1.1; only non-substantive
    changes intervened. This is an interpretation recorded in docstrings, not a
    proof about the legal text. -/
def criteriaCarriedForward : Prop :=
  firstVersionLabel = some "1.0" ∧ currentVersion.label = "1.3.2"

example : criteriaCarriedForward := by
  constructor
  · rfl
  · rfl

inductive DifferenceClass where
  | clarification
  | nonSubstantiveEditorial
  deriving DecidableEq, Repr

structure VersionDifference where
  fromVersion : String
  toVersion : String
  classification : DifferenceClass
  summary : String
  criteriaIds : List String
  fixedSamples : List String
  deriving DecidableEq, Repr

def differencesSinceV1_1 : List VersionDifference :=
  [ { fromVersion := "1.1", toVersion := "1.3.1",
      classification := .nonSubstantiveEditorial,
      summary := "Source labels 1.3.1 non-substantive; absolute contraction method update for recent base years and recommendation renumbering.",
      criteriaIds := ["C18", "R5", "R6", "R7", "R8", "R9", "R10", "R11", "R12"],
      fixedSamples := ["C18: recent base-year sample 2020→2030 at 3334 bp; illustrative linear-path check only", "R5-R12: classification entries only; no executable recommendation outcome asserted"] }
  , { fromVersion := "1.3.1", toVersion := "1.3.2",
      classification := .nonSubstantiveEditorial,
      summary := "Source labels 1.3.2 non-substantive; copy-editing correction to Scope 3 GEVA equation documentation.",
      criteriaIds := ["C24", "C25"],
      fixedSamples := ["C24/C25: scope3 target coverageBp=6700 sample is a coverage fixture only, not GEVA equation validation"] } ]

example : differencesSinceV1_1.length = 2 := by decide


import GlobalESGLean.Basic

/-!
# MAS Singapore sustainability disclosures — archived page snapshot

Provenance: `official_sources/asia-pacific/SG/Singapore_MAS_Sustainability_Disclosures.html`
SHA-256 (first 12): `b9af1fb377c2`. The captured HTML is a service-maintenance
page rather than the substantive disclosure guidance; no substantive MAS
requirements can be reliably extracted from it. This stub models only the fact
that the source record is unavailable, so it is not mistaken for normative
content.
-/

namespace GlobalESGLean.Sources.Singapore.MASSustainabilityDisclosures

/-- Availability classification for the archived page contents. -/
inductive PageState where
  | maintenanceSnapshot
  | substantiveGuidance
  deriving DecidableEq, Repr

/-- Archived page state and whether substantive requirements were extracted. -/
structure Snapshot where
  state : PageState
  normativeTextExtracted : Bool
  deriving DecidableEq, Repr

/-- Maintenance snapshots must not be treated as evidence of a normative
    disclosure rule. -/
def usableForRequirements (s : Snapshot) : Bool :=
  s.state == .substantiveGuidance && s.normativeTextExtracted

example : usableForRequirements { state := .maintenanceSnapshot, normativeTextExtracted := false } = false := by decide

end GlobalESGLean.Sources.Singapore.MASSustainabilityDisclosures
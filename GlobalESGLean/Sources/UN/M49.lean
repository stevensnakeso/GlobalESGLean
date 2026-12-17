import GlobalESGLean.Basic

/-!
# UN M49 inventory metadata

See also: official_sources/europe/_m49/m49.html. This is the UNSD web inventory
"Standard Country or Area Codes for Statistical Use (M49)", not an ESG legal
instrument. It lists country/area names, three-digit M49 numerical codes and
ISO-alpha3 codes, and expressly says groupings are for statistical convenience
and do not imply political affiliation. The assigned SHA256SUMS manifest has no
entry for this file (hash therefore intentionally omitted). A full data-table
formalization is deferred; this metadata module prevents mistaking it for
normative sustainability law.
-/
namespace GlobalESGLean.Sources.UN.M49

/-- Stable source path for the inventory. -/
def sourcePath : String := "official_sources/europe/_m49/m49.html"

/-- M49 is inventory data, not normative ESG legislation. -/
def isNormativeInstrument : Bool := false

/-- The inventory's codes are three-digit numeric strings in the source. -/
def codeWidth : Nat := 3

/-- A compact record for selected M49 rows when clients need typed data. -/
structure AreaCode where
  name : String
  m49 : Nat
  isoAlpha3 : String
  deriving DecidableEq, Repr

/-- Codes are bounded to the three-digit M49 range (leading zeroes are presentation). -/
def validM49 (a : AreaCode) : Prop := a.m49 ≤ 999 ∧ a.isoAlpha3.length = 3

/-- Illustrative row; this is data, not a legal classification. -/
def sampleAfghanistan : AreaCode := ⟨"Afghanistan", 4, "AFG"⟩

example : validM49 sampleAfghanistan := by unfold validM49; decide

end GlobalESGLean.Sources.UN.M49

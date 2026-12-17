import GlobalESGLean.Basic
namespace GlobalESGLean.Sources.Europe.RussiaBoXBRL
/-- Bank of Russia Sustainability XBRL Taxonomy v7.5.1.0 page, SHA256 88063f0955d2. Source: `official_sources/europe/RU/Bank_of_Russia_Sustainability_XBRL_Taxonomy_v7.5.1.0.html`. HTML capture contains navigation/metadata rather than taxonomy concepts. -/
structure TaxonomyMetadata where
  versionMajor : Nat
  versionMinor : Nat
  versionPatch : Nat
  issuer : String
  listingLevels : Nat
  deriving DecidableEq, Repr
/-- Captured taxonomy version metadata. -/
def taxonomy : TaxonomyMetadata := {versionMajor:=7,versionMinor:=5,versionPatch:=1,issuer:="Bank of Russia",listingLevels:=2}
/-- No concept-level XBRL validation is claimed from this head-only capture. -/
def metadataOnly : Bool := true
theorem taxonomy_version : taxonomy.versionMajor = 7 ∧ taxonomy.versionMinor = 5 ∧ taxonomy.versionPatch = 1 := by decide
theorem taxonomy_is_metadata_only : metadataOnly = true := by decide
end GlobalESGLean.Sources.Europe.RussiaBoXBRL

import GlobalESGLean.Basic

/-!
# OJK Regulation POJK 51/POJK.03/2017 (Indonesia sustainable finance)

Provenance: `official_sources/asia-pacific/ID/ID-OJK-POJK-51-2017.pdf`
SHA-256 (first 12): `bc9cd0c6e563`. Issuer: Otoritas Jasa Keuangan (OJK),
Indonesia. Jurisdiction: Indonesia. ESG dimensions: environmental, social,
governance (sustainable finance for financial institutions, issuers and public
companies). Bounded model of the covered-entity and disclosure-record structure.
-/

namespace GlobalESGLean.Sources.Indonesia.OJK51

/-- Sustainable finance report record: covered-entity class flags plus the
    sustainability plan and ESG disclosure attestations. -/
structure Report where
  institution : Bool
  issuer : Bool
  publicCompany : Bool
  plan : Bool
  governance : Bool
  social : Bool
  environmental : Bool
  deriving DecidableEq, Repr

/-- Covered entities must be one of the regulated classes and provide a
    sustainability plan plus governance, social and environmental disclosures. -/
def compliant (r : Report) : Bool :=
  (r.institution || r.issuer || r.publicCompany) &&
  r.plan && r.governance && r.social && r.environmental

/-- Illustrative values only, not an actual OJK submission. -/
def sampleReport : Report :=
  { institution := true, issuer := false, publicCompany := false
    plan := true, governance := true, social := true, environmental := true }

example : compliant sampleReport = true := by decide
example : compliant { sampleReport with plan := false } = false := by decide

end GlobalESGLean.Sources.Indonesia.OJK51
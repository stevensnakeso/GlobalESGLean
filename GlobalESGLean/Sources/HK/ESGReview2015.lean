import GlobalESGLean.Basic

/-!
Source: `official_sources/asia-pacific/HK/history/HKEX_ESG_Review_2015_Consultation_Conclusions_en.pdf`.
SHA-256 `89f27c604627`; HKEX consultation conclusions, December 2015; Hong Kong; environmental, social and governance.
Historical amendment record, modeled as version metadata rather than current compliance law.
-/
namespace GlobalESGLean.Sources.HK.ESGReview2015

/-- Consultation decision marker for the 2015 review. -/
structure Decision where
  year : Nat
  disclosureStrengthened : Bool
  policyMeasurementMonitoring : Bool
  deriving DecidableEq, Repr
/-- Historical decision states the review's aim to strengthen disclosure and support policy/data process. -/
def decisionRecorded (d : Decision) : Bool := d.disclosureStrengthened && d.policyMeasurementMonitoring
/-- 2015 decision record synthetic abstraction. -/
def reviewConclusion : Decision := ⟨2015, true, true⟩
/-- The historical decision flags are recorded. -/
theorem reviewConclusion_recorded : decisionRecorded reviewConclusion = true := by decide
/-- Later 2019 and 2024 versions amend the disclosure framework; do not silently rewrite this record. -/
def versionNote : String := "Preserves the 2015 review history; consult later amendments for current obligations."

end GlobalESGLean.Sources.HK.ESGReview2015

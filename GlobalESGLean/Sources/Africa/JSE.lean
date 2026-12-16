import GlobalESGLean.Basic
namespace GlobalESGLean.Sources.Africa.JSE
/-- JSE Sustainability Disclosure Guidance (draft 6 Dec 2021). Source: `official_sources/africa/ZA/ZA-JSE-SDG-2022.pdf` (SHA256 dac92bbefb10); voluntary guidance. -/
structure GuidanceReport where
  climateRisk : Bool
  socialImpact : Bool
  governance : Bool
  sdgMapping : Bool
  deriving DecidableEq, Repr
/-- Report covers all three ESG pillars. -/
def complete (r : GuidanceReport) : Bool := r.climateRisk && r.socialImpact && r.governance
/-- SDG mapping is an optional enhancement in this guidance. -/
def withSdg (r : GuidanceReport) : Bool := complete r && r.sdgMapping
/-- Illustrative report. -/
def sample : GuidanceReport := {climateRisk:=true,socialImpact:=true,governance:=true,sdgMapping:=true}
theorem sample_complete : complete sample = true := by decide
theorem sample_with_sdg : withSdg sample = true := by decide
end GlobalESGLean.Sources.Africa.JSE

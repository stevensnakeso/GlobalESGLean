import GlobalESGLean.Basic

namespace GlobalESGLean.Standards.TCFD

/-!
# TCFD — Recommended Climate-related Financial Disclosures (Final Report, June 2017)

Provenance: `official_sources/global/TCFD/history/TCFD_Final_Recommendations_2017.pdf`
SHA-256 (first 12): `6db0ec106229`. Issuer: Task Force on Climate-related
Financial Disclosures (TCFD), convened by the Financial Stability Board.
Jurisdiction: global (voluntary disclosure framework).
ESG dimensions: environmental (climate), governance.

The Recommendations organize disclosure around four core elements (the
"TCFD pillars"): governance; strategy; risk management; metrics and targets
(Figure 2 of the source), each with specific recommended disclosures
(lettered a, b, c … in the source's Figure 4), including the
scenario-resilience disclosure taking into consideration climate-related
scenarios with a 2°C-or-lower scenario.
-/

/-- The four TCFD core elements (pillars). -/
inductive Pillar where
  | governance
  | strategy
  | riskManagement
  | metricsAndTargets
  deriving DecidableEq, Repr

/-- The recommended climate-related financial disclosures, as modeled here.
    Identifiers follow the source's lettering within each pillar. -/
structure RecommendedDisclosure where
  pillar : Pillar
  identifier : String
  subject : String
  deriving Repr

/-- The four pillars in the source's Figure 2 order. -/
def pillarOrder : List Pillar :=
  [Pillar.governance, Pillar.strategy, Pillar.riskManagement, Pillar.metricsAndTargets]

/-- The recommended disclosures under each core element, following the source's
    Figure 4 lettering (subject texts abbreviated). -/
def recommendedDisclosures : List RecommendedDisclosure :=
  [ { pillar := Pillar.governance, identifier := "a"
      subject := "Describe the board's oversight of climate-related risks and opportunities" }
  , { pillar := Pillar.governance, identifier := "b"
      subject := "Describe management's role in assessing and managing climate-related risks and opportunities" }
  , { pillar := Pillar.strategy, identifier := "a"
      subject := "Describe the climate-related risks and opportunities the organization has identified over the short, medium, and long term" }
  , { pillar := Pillar.strategy, identifier := "b"
      subject := "Describe the impact of climate-related risks and opportunities on the organization's businesses, strategy, and financial planning" }
  , { pillar := Pillar.strategy, identifier := "c"
      subject := "Describe the resilience of the organization's strategy, taking into consideration different climate-related scenarios, including a 2°C or lower scenario" }
  , { pillar := Pillar.riskManagement, identifier := "a"
      subject := "Describe the organization's processes for identifying and assessing climate-related risks" }
  , { pillar := Pillar.riskManagement, identifier := "b"
      subject := "Describe the organization's processes for managing climate-related risks" }
  , { pillar := Pillar.riskManagement, identifier := "c"
      subject := "Describe how processes for identifying, assessing, and managing climate-related risks are integrated into the organization's overall risk management" }
  , { pillar := Pillar.metricsAndTargets, identifier := "a"
      subject := "Disclose the metrics used by the organization to assess climate-related risks and opportunities in line with its strategy and risk management process" }
  , { pillar := Pillar.metricsAndTargets, identifier := "b"
      subject := "Disclose Scope 1, Scope 2, and, if appropriate, Scope 3 greenhouse gas (GHG) emissions, and the related risks" }
  , { pillar := Pillar.metricsAndTargets, identifier := "c"
      subject := "Describe the targets used by the organization to manage climate-related risks and opportunities and performance against targets" } ]

/-- Coverage check: an organization disclosing against the framework should
    address all four pillars. -/
structure DisclosureReport where
  organizationName : String
  coveredPillars : List Pillar
  scenarioResilienceDisclosed : Bool
  deriving Repr

def coversAllPillars (r : DisclosureReport) : Prop :=
  pillarOrder.all (fun p => r.coveredPillars.contains p)

/-- The scenario-resilience disclosure (strategy pillar) is one of the Task
    Force's key recommended disclosures. -/
def scenarioDisclosureSatisfied (r : DisclosureReport) : Prop :=
  r.scenarioResilienceDisclosed

/-! ## Illustrative example (not an actual reported disclosure) -/

def sampleReport : DisclosureReport :=
  { organizationName := "Illustrative Insurer"
    coveredPillars := pillarOrder
    scenarioResilienceDisclosed := true }

example : sampleReport.coveredPillars.length = 4 := by decide
example : sampleReport.scenarioResilienceDisclosed = true := by decide

end GlobalESGLean.Standards.TCFD
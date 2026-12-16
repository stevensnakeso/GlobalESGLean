import GlobalESGLean.Basic

/-!
# Corporate Sustainability Reporting Directive (CSRD), Directive (EU) 2022/2464

Authentic source: OJ L 322, 16.12.2022, p. 15; CELEX `32022L2464`; PDF
`official_sources/europe/EU/CELEX%3A32022L2464%3AEN%3ATXT.pdf`, SHA-256 prefix
`75e720eb787d`. Authentic OJ text manually retrieved 2026-12-16; the mirrored
HTML file remains a head-only capture. Enacted text, not consolidated.

Selective bounded formalization: selected amended requirements in Directive
2013/34/EU as introduced by CSRD Article 1, especially Articles 19a and 29a,
assurance through Article 34 and CSRD Article 3. Undertaking scope, materiality,
assurance engagements, and report contents are modeled as supplied Boolean/
integer inputs, not a complete compliance test. Value-chain disclosures reflect
the reporting reach, not a direct duty imposed on every value-chain actor.
-/
namespace GlobalESGLean.Sources.EU.CSRD

/-- CELEX identifier. -/
def celex : String := "32022L2464"
/-- Original head-only mirrored HTML path (the authentic PDF is separately cited above). -/
def sourcePath : String := "official_sources/europe/EU/CSRD-2022-2464.html"
/-- Authentic OJ PDF SHA-256 prefix. -/
def sourceSHA256Short : String := "75e720eb787d"
/-- The operative text is available in the authentic OJ PDF. -/
def normativeTextAvailable : Bool := true

/-- Article 19a undertaking categories, simplified to the main individual-reporting
    populations. `listedSME` excludes micro-undertakings in this abstraction. -/
inductive UndertakingCategory where
  | large | listedSME | publicInterestOver500 | parentLargeGroup | thirdCountryBranch
  deriving DecidableEq, Repr

/-- Selected evidence of reporting scope. Threshold quantities are employee counts. -/
structure ScopeFacts where
  category : UndertakingCategory
  employees : Nat
  microUndertaking : Bool
  deriving DecidableEq, Repr

/-- Simplified Article 19a/29a gate: large undertakings and large-group parents;
    listed SME route excludes micro-undertakings. EU scope/individual exceptions
    and consolidation exemptions remain outside this model. -/
def inSelectedScope (s : ScopeFacts) : Bool :=
  match s.category with
  | .large | .parentLargeGroup => true
  | .listedSME => !s.microUndertaking
  | .publicInterestOver500 => s.employees > 500
  | .thirdCountryBranch => false

/-- Article 19a(1): selected qualitative reporting areas. -/
inductive DisclosureTopic where
  | businessModel | policiesDueDiligence | outcomes | principalRisks | keyIndicators
  deriving DecidableEq, Repr

/-- Article 19a report components; `valueChain` includes own operations,
    products/services and business relationships as relevant. -/
structure SustainabilityReport where
  topics : List DisclosureTopic
  coversValueChain : Bool
  dueDiligenceProcess : Bool
  climateTransitionPlan : Bool
  preparedUnderESRS : Bool
  deriving DecidableEq, Repr

/-- Selected Article 19a(1) topic completeness (five statutory reporting areas). -/
def hasCoreTopics (r : SustainabilityReport) : Bool :=
  [DisclosureTopic.businessModel, DisclosureTopic.policiesDueDiligence,
   DisclosureTopic.outcomes, DisclosureTopic.principalRisks,
   DisclosureTopic.keyIndicators].all r.topics.contains

/-- Selected reporting gate: in-scope filing includes core topics, value-chain
    information and ESRS basis. Not a representation of all ESRS datapoints. -/
def selectedReportingRequirement (s : ScopeFacts) (r : SustainabilityReport) : Prop :=
  inSelectedScope s = true →
    hasCoreTopics r = true ∧ r.coversValueChain = true ∧ r.preparedUnderESRS = true

/-- Article 34 assurance modeled by engagement level and authorized provider. -/
inductive AssuranceLevel where
  | limited | reasonable
  deriving DecidableEq, Repr

inductive AssuranceProvider where
  | statutoryAuditor | auditFirm | independentAssuranceProvider
  deriving DecidableEq, Repr

structure AssuranceEvidence where
  level : AssuranceLevel
  provider : AssuranceProvider
  opinionProvided : Bool
  deriving DecidableEq, Repr

/-- Selected assurance rule: an opinion is required and the provider must be a
    statutory auditor/audit firm or a nationally permitted independent provider.
    The enacted framework begins with limited assurance; reasonable assurance
    transition/standards are not encoded here. -/
def assuranceRequirement (a : AssuranceEvidence) : Prop :=
  a.opinionProvided = true ∧
    (a.provider = AssuranceProvider.statutoryAuditor ∨
     a.provider = AssuranceProvider.auditFirm ∨
     a.provider = AssuranceProvider.independentAssuranceProvider)

def sampleLargeScope : ScopeFacts := ⟨.large, 1200, false⟩
def sampleReport : SustainabilityReport :=
  ⟨[.businessModel, .policiesDueDiligence, .outcomes, .principalRisks, .keyIndicators],
   true, true, true, true⟩
def sampleAssurance : AssuranceEvidence := ⟨.limited, .statutoryAuditor, true⟩

example : inSelectedScope sampleLargeScope = true := by decide
example : hasCoreTopics sampleReport = true := by decide
example : selectedReportingRequirement sampleLargeScope sampleReport := by
  intro h
  exact ⟨by decide, rfl, rfl⟩
example : assuranceRequirement sampleAssurance := by unfold assuranceRequirement; decide
example : inSelectedScope ⟨.listedSME, 15, true⟩ = false := by decide

end GlobalESGLean.Sources.EU.CSRD

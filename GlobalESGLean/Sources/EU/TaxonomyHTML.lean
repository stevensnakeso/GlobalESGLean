import GlobalESGLean.Basic

/-!
# EU Taxonomy Regulation: bounded framework model

Source: Official Journal L 198, 22.6.2020, p. 13; Regulation (EU) 2020/852,
CELEX 32020R0852. Authentic OJ text manually retrieved 2026-12-16;
`official_sources/europe/EU/CELEX%3A32020R0852%3AEN%3ATXT.pdf`, SHA-256 prefix
`06afd11332ef`. The mirrored HTML file remains a head-only capture.

Bounded model of the six objectives, the Article 3 eligibility conjunction,
Articles 10–15 contribution route references, Article 17 DNSH, Article 18
minimum safeguards, Article 8 reporting, and Article 19 screening-criteria
quality. It does not determine scientific facts, apply the detailed delegated
technical screening criteria, decide activity-specific thresholds, or establish
legal compliance; those are supplied facts or external assessments.
-/
namespace GlobalESGLean.Sources.EU.TaxonomyHTML
/-- CELEX metadata. -/
def celex : String := "32020R0852"
/-- Assigned source path. -/
def sourcePath : String := "official_sources/europe/EU/EU-Taxonomy-2020-852.html"
/-- Short checksum of the mirrored HTML. -/
def sourceSHA256Short : String := "58f420ad7191"
/-- Operative text is modeled from the separately retrieved OJ PDF. -/
def normativeTextAvailable : Bool := true

/-- Article 9's six environmental objectives. -/
inductive EnvironmentalObjective where
  | climateMitigation | climateAdaptation | waterAndMarineResources
  | circularEconomy | pollutionPrevention | biodiversityAndEcosystems
  deriving DecidableEq, Repr

/-- Article 3(a) contribution status, supplied as an assessed input. -/
structure EconomicActivity where
  name : String
  contributesSubstantially : Bool
  dnsHarmFree : Bool
  minimumSafeguardsMet : Bool
  technicalScreeningCriteriaMet : Bool
  deriving DecidableEq, Repr

/-- Article 3: an activity is taxonomy-aligned only if all four gates hold. -/
def taxonomyAligned (a : EconomicActivity) : Prop :=
  a.contributesSubstantially = true ∧ a.dnsHarmFree = true ∧
  a.minimumSafeguardsMet = true ∧ a.technicalScreeningCriteriaMet = true

/-- Executable counterpart to the four Article 3 conditions. -/
def taxonomyAlignedCheck (a : EconomicActivity) : Bool :=
  a.contributesSubstantially && a.dnsHarmFree && a.minimumSafeguardsMet &&
    a.technicalScreeningCriteriaMet

/-- Article 17's six-objective DNSH assessment, abstracted as six assessed outcomes. -/
structure DNSHAssessment where
  climateMitigation : Bool
  climateAdaptation : Bool
  waterAndMarineResources : Bool
  circularEconomy : Bool
  pollutionPrevention : Bool
  biodiversityAndEcosystems : Bool
  deriving DecidableEq, Repr

/-- No significant harm must hold across each of Article 9's objectives. -/
def noSignificantHarm (d : DNSHAssessment) : Prop :=
  d.climateMitigation = true ∧ d.climateAdaptation = true ∧
  d.waterAndMarineResources = true ∧ d.circularEconomy = true ∧
  d.pollutionPrevention = true ∧ d.biodiversityAndEcosystems = true

/-- Article 17 threshold facts are intentionally not calculated here. -/
def noSignificantHarmCheck (d : DNSHAssessment) : Bool :=
  d.climateMitigation && d.climateAdaptation && d.waterAndMarineResources &&
    d.circularEconomy && d.pollutionPrevention && d.biodiversityAndEcosystems

/-- Article 18 represents safeguards by a single assessed result; the legislation
refers to OECD MNE Guidelines, UN Guiding Principles, ILO fundamental conventions,
and the International Bill of Human Rights. -/
structure MinimumSafeguards where
  complianceWithReferencedStandards : Bool
  deriving DecidableEq, Repr

def safeguardsSatisfied (s : MinimumSafeguards) : Prop :=
  s.complianceWithReferencedStandards = true

/-- Article 8 reporting applies according to the undertaking's applicable scope. -/
structure Article8Disclosure where
  undertakingInScope : Bool
  taxonomyTurnoverPercent : Nat
  taxonomyCapexPercent : Nat
  taxonomyOpexPercent : Nat
  reportsMethodology : Bool
  deriving DecidableEq, Repr

/-- Whole-number percentages are bounded to 0–100 in this model, and required only
when the Article 8 undertaking-scope premise is supplied. Rounding rules omitted. -/
def validPercent (n : Nat) : Prop := n ≤ 100

def article8ReportWellFormed (r : Article8Disclosure) : Prop :=
  r.undertakingInScope = true →
    validPercent r.taxonomyTurnoverPercent ∧ validPercent r.taxonomyCapexPercent ∧
    validPercent r.taxonomyOpexPercent ∧ r.reportsMethodology = true

/-- Article 10–15 identify substantial-contribution routes; the precise tests are
objective-specific and established through Commission delegated acts. -/
structure ContributionRoute where
  objective : EnvironmentalObjective
  routeCriteriaAssessed : Bool
  deriving DecidableEq, Repr

/-- Illustrative, not a legal classification or a representation of an actual issuer. -/
def sampleActivity : EconomicActivity :=
  ⟨"illustrative assessed activity", true, true, true, true⟩

def sampleDNSH : DNSHAssessment := ⟨true, true, true, true, true, true⟩

def sampleDisclosure : Article8Disclosure := ⟨true, 40, 30, 20, true⟩

example : taxonomyAligned sampleActivity := by unfold taxonomyAligned sampleActivity; decide
example : taxonomyAlignedCheck sampleActivity = true := by decide
example : noSignificantHarm sampleDNSH := by unfold noSignificantHarm sampleDNSH; decide
example : article8ReportWellFormed sampleDisclosure := by
  unfold article8ReportWellFormed sampleDisclosure validPercent
  decide
example : (List.range 6).length = 6 := by decide

end GlobalESGLean.Sources.EU.TaxonomyHTML

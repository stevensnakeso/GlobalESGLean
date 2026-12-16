import GlobalESGLean.Basic
/-!
# ESRS enacted OJ text: selected bounded formalization

Source: Commission Delegated Regulation (EU) 2023/2772, OJ L, 22.12.2023,
CELEX 32023R2772, Annex I (ESRS 1, ESRS 2, topical ESRS), enacted OJ PDF
`official_sources/europe/EU/OJ%3AL_202302772%3AEN%3ATXT.pdf`, SHA-256
6ec2d176f65d. Authentic OJ text manually retrieved 2026-12-16; the mirrored
HTML file remains a head-only capture. The enacted OJ text is modeled here at
selected architecture and E1 levels, not exhaustively. Existing
`Sources/EU/ESRS.lean` and `ESRSConsolidated2025.lean` formalize selected
provisions from an archived consolidated PDF; this module adds enacted-text
structure and does not duplicate their materiality/GHG calculations. It is not
a legal compliance checker; applicability, judgments, boundaries and evidence
remain externally supplied.
-/
namespace GlobalESGLean.Sources.EU.ESRSHTML
/-- CELEX identifier retained for the head-only mirror. -/
def celex : String := "32023R2772"
/-- The assigned mirrored HTML path (not the substantive source used here). -/
def sourcePath : String := "official_sources/europe/EU/ESRS-2023-2772.html"
/-- Short checksum of the mirrored HTML capture. -/
def sourceSHA256Short : String := "af5f58ef64de"
/-- Operative normative text is available from the manually retrieved OJ PDF. -/
def normativeTextAvailable : Bool := true
/-- OJ citation for the enacted instrument. -/
def ojCitation : String := "OJ L, 22.12.2023, 2023/2772"
/-- Short checksum prefix of the authentic enacted OJ PDF. -/
def ojPDFSHA256Short : String := "6ec2d176f65d"

/-- Cross-cutting standards applicable across reporting topics. -/
inductive CrossCuttingStandard where
  | esrs1GeneralRequirements | esrs2GeneralDisclosures
  deriving DecidableEq, Repr

/-- ESRS topical standards listed in Annex I: five environmental, four social,
and one governance standard. -/
inductive TopicalStandard where
  | e1ClimateChange | e2Pollution | e3WaterAndMarineResources
  | e4BiodiversityAndEcosystems | e5ResourceUseAndCircularEconomy
  | s1OwnWorkforce | s2WorkersInValueChain | s3AffectedCommunities
  | s4ConsumersAndEndUsers | g1BusinessConduct
  deriving DecidableEq, Repr

/-- Annex I's topical coverage, by the official standard family. -/
def topicalStandards : List TopicalStandard :=
  [.e1ClimateChange, .e2Pollution, .e3WaterAndMarineResources,
   .e4BiodiversityAndEcosystems, .e5ResourceUseAndCircularEconomy,
   .s1OwnWorkforce, .s2WorkersInValueChain, .s3AffectedCommunities,
   .s4ConsumersAndEndUsers, .g1BusinessConduct]

/-- A bounded representation of the disclosure architecture. Requirement IDs
are labels (e.g. E1-6), while datapoints are separately countable items; this
captures the distinction without claiming a complete machine-readable mapping. -/
structure DisclosureRequirement where
  standard : TopicalStandard
  id : String
  title : String
  deriving DecidableEq, Repr

/-- A requirement may contain a multiplicity of separately reported datapoints. -/
structure Datapoint where
  requirementId : String
  label : String
  mandatoryWhenApplicable : Bool
  deriving DecidableEq, Repr

/-- ESRS 2 disclosures are a cross-cutting baseline alongside applicable topical
requirements; this is an architecture marker, not an applicability algorithm. -/
structure ReportingArchitecture where
  generalRequirements : CrossCuttingStandard
  generalDisclosures : CrossCuttingStandard
  topical : List TopicalStandard
  disclosureRequirements : List DisclosureRequirement
  datapoints : List Datapoint
  deriving Repr

/-- E1 Disclosure Requirements, as enumerated in Annex I (E1-1 through E1-9). -/
def e1Requirements : List DisclosureRequirement := [
  ⟨.e1ClimateChange, "E1-1", "Transition plan for climate change mitigation"⟩,
  ⟨.e1ClimateChange, "E1-2", "Policies related to climate change mitigation and adaptation"⟩,
  ⟨.e1ClimateChange, "E1-3", "Actions and resources in relation to climate change policies"⟩,
  ⟨.e1ClimateChange, "E1-4", "Targets related to climate change mitigation and adaptation"⟩,
  ⟨.e1ClimateChange, "E1-5", "Energy consumption and mix"⟩,
  ⟨.e1ClimateChange, "E1-6", "Gross Scopes 1, 2, 3 and Total GHG emissions"⟩,
  ⟨.e1ClimateChange, "E1-7", "GHG removals and GHG mitigation projects financed through carbon credits"⟩,
  ⟨.e1ClimateChange, "E1-8", "Internal carbon pricing"⟩,
  ⟨.e1ClimateChange, "E1-9", "Anticipated financial effects from material physical and transition risks and potential climate-related opportunities"⟩]

/-- Selective, structured E1 provision map: requirement identifier, operative
paragraph span, and the principal disclosed content. Paragraph spans cite the
main disclosure requirement, not all application guidance, phase-ins, or
cross-references. -/
structure E1RequirementDetail where
  id : String
  paragraphs : String
  datapointReferences : List String
  deriving DecidableEq, Repr

/-- Main-text E1 requirement map (OJ Annex I, ESRS E1 paragraphs 14-72). The
listed content is selective and does not imply a complete datapoint catalogue. -/
def e1RequirementDetails : List E1RequirementDetail := [
  ⟨"E1-1", "14-17", ["transition plan", "1.5°C compatibility", "decarbonisation levers and key actions", "CapEx/funding", "locked-in emissions", "Taxonomy alignment plans"]⟩,
  ⟨"E1-2", "25", ["climate mitigation and adaptation policies"]⟩,
  ⟨"E1-3", "26-29", ["mitigation/adaptation actions", "allocated resources"]⟩,
  ⟨"E1-4", "30-34", ["climate targets", "GHG reduction targets", "target methodology and progress"]⟩,
  ⟨"E1-5", "35-43", ["total energy consumption", "fossil/nuclear/renewable energy mix", "energy intensity"]⟩,
  ⟨"E1-6", "44-55", ["gross Scope 1", "gross Scope 2 location-based and market-based", "significant Scope 3 categories", "total GHG emissions by Scope 2 basis", "GHG intensity"]⟩,
  ⟨"E1-7", "56-61", ["GHG removals and storage", "carbon-credit projects financed", "quality and integrity information"]⟩,
  ⟨"E1-8", "62-63", ["internal carbon pricing schemes", "price per metric tonne CO2eq", "covered emissions and application"]⟩,
  ⟨"E1-9", "64-69", ["anticipated financial effects of material physical and transition risks", "potential climate-related opportunities"]⟩]

/-- E1-6's core disclosed emission datapoints; units follow paragraph 44. -/
def e1GHGDatapoints : List Datapoint := [
  ⟨"E1-6", "gross Scope 1 GHG emissions (metric tonnes CO2eq)", true⟩,
  ⟨"E1-6", "gross Scope 2 GHG emissions (metric tonnes CO2eq)", true⟩,
  ⟨"E1-6", "gross Scope 3 GHG emissions (metric tonnes CO2eq)", true⟩,
  ⟨"E1-6", "total GHG emissions (metric tonnes CO2eq)", true⟩,
  ⟨"E1-6", "Scope 2 location-based emissions", true⟩,
  ⟨"E1-6", "Scope 2 market-based emissions", true⟩,
  ⟨"E1-6", "emissions from each significant Scope 3 category", true⟩]

/-- Bounded whole-number emission amounts (tonnes CO2eq); not a replacement for
an undertaking's GHG inventory or emissions methodology. -/
structure E1GHGRecord where
  scope1 : Nat
  scope2Location : Nat
  scope2Market : Nat
  scope3 : Nat
  deriving DecidableEq, Repr

/-- E1-6 paragraph 52 total using location-based Scope 2. -/
def locationTotal (g : E1GHGRecord) : Nat := g.scope1 + g.scope2Location + g.scope3
/-- E1-6 paragraph 52 total using market-based Scope 2. -/
def marketTotal (g : E1GHGRecord) : Nat := g.scope1 + g.scope2Market + g.scope3

/-- E1-6 paragraph 52: totals sum gross Scope 1, 2 and 3, with the two Scope 2
measurement bases kept distinct. -/
def reportedTotalsValid (g : E1GHGRecord) (location market : Nat) : Prop :=
  location = locationTotal g ∧ market = marketTotal g

/-- A selected record of other E1-6 disclosures. Paragraphs 48-51 call for
Scope 1 ETS percentage, both Scope 2 methods, disaggregation of Scope 1/2
between group and operationally controlled investees, and significant Scope 3
categories. The boolean evidence is asserted input, not independently verified. -/
structure E1DisclosureEvidence where
  scope1ETSShare : Bool
  scope2LocationAndMarket : Bool
  groupAndControlledInvesteesSeparated : Bool
  significantScope3Categories : Bool
  targetsDisclosed : Bool
  internalControlsOverReporting : Bool
  deriving DecidableEq, Repr

/-- A selective E1 reporting gate, conditional on the selected requirements
being applicable; controls refer to the general risk/control disclosure context. -/
def selectedE1Gate (e : E1DisclosureEvidence) : Prop :=
  e.scope1ETSShare = true ∧ e.scope2LocationAndMarket = true ∧
  e.groupAndControlledInvesteesSeparated = true ∧
  e.significantScope3Categories = true ∧ e.targetsDisclosed = true ∧
  e.internalControlsOverReporting = true

/-- Illustrative, non-issuer inventory. -/
def sampleGHG : E1GHGRecord := ⟨100, 200, 150, 700⟩
example : topicalStandards.length = 10 := by decide
example : e1Requirements.length = 9 := by decide
example : e1RequirementDetails.length = 9 := by decide
example : (e1RequirementDetails.map E1RequirementDetail.id).getLast? = some "E1-9" := by decide
example : ((e1RequirementDetails[5]!).datapointReferences.length) = 5 := by decide
example : e1GHGDatapoints.length = 7 := by decide
example : locationTotal sampleGHG = 1000 := by decide
example : marketTotal sampleGHG = 950 := by decide
example : reportedTotalsValid sampleGHG 1000 950 := by unfold reportedTotalsValid; decide

end GlobalESGLean.Sources.EU.ESRSHTML

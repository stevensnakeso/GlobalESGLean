import GlobalESGLean.Basic
/-!
# Climate technical screening criteria: selected structure

Source: Commission Delegated Regulation (EU) 2021/2139 of 4 June 2021,
OJ L 442, 9.12.2021, CELEX 32021R2139, Annexes I–II; authentic enacted OJ
PDF `official_sources/europe/EU/CELEX%3A32021R2139%3AEN%3ATXT.pdf`, SHA-256
prefix a87354152a71. Authentic OJ text manually retrieved 2026-12-16; mirrored
HTML remains a head-only capture. This bounded model formalizes the Annex I
mitigation / Annex II adaptation structure and the per-activity substantial-
contribution plus applicable DNSH shape. It samples no exhaustive criteria
rows and does not determine eligibility, thresholds, safeguards, evidence or
current consolidated law. The enacted 2021 text is distinguished from later
amendments/consolidations and is not substituted for them.
-/
namespace GlobalESGLean.Sources.EU.ClimateDelegatedHTML
/-- CELEX identifier. -/
def celex : String := "32021R2139"
/-- Assigned mirrored HTML source path. -/
def sourcePath : String := "official_sources/europe/EU/Climate-Delegated-2021-2139.html"
/-- Short checksum of the HTML head capture. -/
def sourceSHA256Short : String := "9cccf6962d"
/-- Operative normative content is available from the manually retrieved PDF. -/
def normativeTextAvailable : Bool := true
/-- OJ issue citation. -/
def ojCitation : String := "OJ L 442, 9.12.2021"
/-- Short checksum prefix of the authentic enacted OJ PDF. -/
def ojPDFSHA256Short : String := "a87354152a71"

/-- Climate objective addressed by the delegated act. -/
inductive ClimateObjective where
  | mitigation | adaptation
  deriving DecidableEq, Repr

/-- Annex-to-objective organization in the enacted instrument. -/
def annexFor : ClimateObjective → Nat
  | .mitigation => 1
  | .adaptation => 2

/-- Main environmental objectives against which these climate activities have
DNSH screening; this list is a model-level enumeration, not the criteria text. -/
inductive OtherEnvironmentalObjective where
  | pollution | water | circularEconomy | biodiversity
  deriving DecidableEq, Repr

/-- Technical screening criteria may be quantitative thresholds/minima,
relative improvement, qualitative performance, process/practice requirements,
or an activity description (Recital 3). -/
inductive CriterionForm where
  | quantitativeThreshold | relativeImprovement | qualitativePerformance
  | processOrPractice | activityDescription
  deriving DecidableEq, Repr

/-- Abstract annex activity row, with bounded sample data only. Thresholds are
integers supplied as parameters, without asserting any particular legal value. -/
structure ScreeningCriteriaRow where
  activityCode : String
  activityName : String
  objective : ClimateObjective
  substantialContributionForm : CriterionForm
  substantialContributionCondition : String
  dnsHRequired : Bool
  dnsHConditions : List String
  sourceReference : String
  deriving DecidableEq, Repr

/-- A row meets the modeled screen only when substantial contribution and all
applicable DNSH conditions are represented as satisfied. -/
structure CriteriaAssessment where
  substantialContribution : Bool
  dnsHChecksSatisfied : Bool
  deriving DecidableEq, Repr

def qualifiesUnderModel (row : ScreeningCriteriaRow) (a : CriteriaAssessment) : Prop :=
  a.substantialContribution = true ∧ (row.dnsHRequired = false ∨ a.dnsHChecksSatisfied = true)

/-- Per Annex activity, the model keeps the contribution test distinct from
DNSH. This is only the logical shape, not a full legal assessment. -/
def assessmentCheck (row : ScreeningCriteriaRow) (a : CriteriaAssessment) : Bool :=
  a.substantialContribution && (!row.dnsHRequired || a.dnsHChecksSatisfied)

 /-- Representative enacted activity rows, not a full transcription of the Annexes.
Conditions are concise paraphrases; all six environmental objectives and detailed
thresholds/application rules are not exhaustively encoded. -/
def representativeCriteriaRows : List ScreeningCriteriaRow := [
  ⟨"4.1", "Electricity generation using solar photovoltaic technology", .mitigation,
    .activityDescription, "The activity generates electricity using solar PV technology.", true,
    ["Adaptation: comply with Annex I Appendix A", "Water: N/A", "Circular economy: assess availability and, where feasible, use durable, recyclable, dismantlable and refurbishable equipment", "Pollution: N/A", "Biodiversity: comply with Annex I Appendix D"],
    "Annex I, section 4.1"⟩,
  ⟨"4.3", "Electricity generation from wind power", .mitigation,
    .activityDescription, "The activity generates electricity from wind power.", true,
    ["Adaptation: comply with Annex I Appendix A", "Water: N/A", "Circular economy: assess availability and, where feasible, use durable, recyclable, dismantlable and refurbishable equipment", "Pollution: N/A", "Biodiversity: comply with Annex I Appendix D"],
    "Annex I, section 4.3"⟩,
  ⟨"1.1", "Afforestation", .adaptation, .processOrPractice,
    "Implement physical and non-physical adaptation solutions that substantially reduce the most important material physical climate risks, identified by a robust climate risk and vulnerability assessment.", true,
    ["Mitigation: prior afforestation plan of at least five years (or national minimum), continuously updated; subsequent forest management plan of at least ten years", "Water: apply relevant DNSH criteria", "Circular economy/pollution/biodiversity: apply relevant DNSH criteria", "Adaptation solutions must not adversely affect others' resilience, should favour nature-based solutions where possible, align with adaptation plans, and be monitored"],
    "Annex II, section 1.1"⟩,
  ⟨"1.2", "Rehabilitation and restoration of forests, including restoration of forest ecosystems", .adaptation,
    .processOrPractice, "Implement physical and non-physical adaptation solutions that substantially reduce the most important material physical climate risks, identified by robust assessment.", true,
    ["Mitigation: meet the activity's Annex II forest-management and mitigation DNSH criteria", "Other environmental objectives: meet applicable Annex II DNSH criteria"],
    "Annex II, section 1.2"⟩]

/-- Illustrative row shape only (no claim about its precise criterion). -/
def illustrativeMitigationRow : ScreeningCriteriaRow :=
  ⟨"sample", "illustrative economic activity", .mitigation, .quantitativeThreshold,
    "illustrative contribution condition", true, ["illustrative DNSH condition"], "illustrative only"⟩

/-- Illustrative row shape only. -/
def illustrativeAdaptationRow : ScreeningCriteriaRow :=
  ⟨"sample", "illustrative economic activity", .adaptation, .processOrPractice,
    "illustrative contribution condition", true, ["illustrative DNSH condition"], "illustrative only"⟩

example : annexFor .mitigation = 1 := by decide
example : annexFor .adaptation = 2 := by decide
example : qualifiesUnderModel illustrativeMitigationRow ⟨true, true⟩ := by
  unfold qualifiesUnderModel illustrativeMitigationRow; decide
example : ¬ qualifiesUnderModel illustrativeMitigationRow ⟨true, false⟩ := by
  unfold qualifiesUnderModel illustrativeMitigationRow; decide
example : assessmentCheck illustrativeAdaptationRow ⟨true, true⟩ = true := by decide
example : assessmentCheck illustrativeAdaptationRow ⟨false, true⟩ = false := by decide

end GlobalESGLean.Sources.EU.ClimateDelegatedHTML

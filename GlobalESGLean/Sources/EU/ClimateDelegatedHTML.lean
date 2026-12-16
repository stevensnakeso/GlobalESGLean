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
  dnsHRequired : Bool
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

/-- Illustrative row shape only (no claim about its precise criterion). -/
def illustrativeMitigationRow : ScreeningCriteriaRow :=
  ⟨"sample", "illustrative economic activity", .mitigation, .quantitativeThreshold, true⟩

/-- Illustrative row shape only. -/
def illustrativeAdaptationRow : ScreeningCriteriaRow :=
  ⟨"sample", "illustrative economic activity", .adaptation, .processOrPractice, true⟩

example : annexFor .mitigation = 1 := by decide
example : annexFor .adaptation = 2 := by decide
example : qualifiesUnderModel illustrativeMitigationRow ⟨true, true⟩ := by
  unfold qualifiesUnderModel illustrativeMitigationRow; decide
example : ¬ qualifiesUnderModel illustrativeMitigationRow ⟨true, false⟩ := by
  unfold qualifiesUnderModel illustrativeMitigationRow; decide
example : assessmentCheck illustrativeAdaptationRow ⟨true, true⟩ = true := by decide
example : assessmentCheck illustrativeAdaptationRow ⟨false, true⟩ = false := by decide

end GlobalESGLean.Sources.EU.ClimateDelegatedHTML

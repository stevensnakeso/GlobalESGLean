import GlobalESGLean.Basic

/-!
# GRI 1: Foundation 2021
Source: official_sources/global/GRI/GRI_1_Foundation_2021.pdf
SHA256: 01d09cacf7cb. Issuer: GSSB/GRI. Jurisdiction: global.
ESG dimensions: environmental, social, governance. Effective 1 January 2023.
IMPORTANT: despite its English repository filename, this artifact is the Italian
translation “GRI 1: Principi di rendicontazione 2021”. Selected sections 2–4:
impact materiality, nine in-accordance requirements, omission restrictions, and
with-reference distinction. Evidence flags are not proof of substantive report quality.
-/
namespace GlobalESGLean.Standards.GRI.Foundation

/-- Four permitted omission reasons; there is no catch-all reason. -/
inductive OmissionReason where
  | notApplicable | legalProhibition | confidentiality | unavailableIncomplete
  deriving DecidableEq, Repr

/-- Disclosure families relevant to the non-omittable exceptions. -/
inductive Disclosure where
  | general (number : Nat)
  | materialTopics (number : Nat)
  | topicSpecific (identifier : String)
  deriving DecidableEq, Repr

/-- GRI 2-1 through 2-5 and GRI 3-1/3-2 cannot use reasons for omission. -/
def omissionAllowed : Disclosure → Bool
  | .general n => !(1 ≤ n && n ≤ 5)
  | .materialTopics n => !(n == 1 || n == 2)
  | .topicSpecific _ => true

/-- Omission evidence, with additional recovery-plan information for missing data. -/
structure Omission where
  disclosure : Disclosure
  reason : OmissionReason
  explanation : String
  missingInformationSpecified : Bool
  stepsAndTimeframe : Bool
  inContentIndex : Bool
  deriving Repr

/-- Table 1 explanation and index obligations, respecting non-omittable disclosures. -/
def ValidOmission (o : Omission) : Prop :=
  omissionAllowed o.disclosure = true ∧ o.explanation ≠ "" ∧ o.inContentIndex = true ∧
  (o.reason = .unavailableIncomplete →
    o.missingInformationSpecified = true ∧ o.stepsAndTimeframe = true)

instance (o : Omission) : Decidable (ValidOmission o) := by
  unfold ValidOmission
  infer_instance

/-- Eight reporting principles, retained as attestations rather than numeric scores. -/
structure Principles where
  accuracy : Bool
  balance : Bool
  clarity : Bool
  comparability : Bool
  completeness : Bool
  sustainabilityContext : Bool
  timeliness : Bool
  verifiability : Bool
  deriving Repr

/-- All eight principles must be applied. -/
def PrinciplesApplied (p : Principles) : Prop :=
  p.accuracy = true ∧ p.balance = true ∧ p.clarity = true ∧ p.comparability = true ∧
  p.completeness = true ∧ p.sustainabilityContext = true ∧ p.timeliness = true ∧
  p.verifiability = true

/-- The nine section 3 requirements; flags include applicable sector-standard review. -/
structure Report where
  principles : Principles
  generalDisclosures : Bool
  materialTopicsDetermined : Bool
  applicableSectorStandardsUsed : Bool
  gri3Disclosures : Bool
  relevantTopicDisclosures : Bool
  omissions : List Omission
  contentIndex : Bool
  statementOfUse : Bool
  notifiedGRI : Bool
  deriving Repr

/-- Selected in-accordance conditions: nine requirements, not merely cited disclosures. -/
def InAccordance (r : Report) : Prop :=
  PrinciplesApplied r.principles ∧ r.generalDisclosures = true ∧
  r.materialTopicsDetermined = true ∧ r.applicableSectorStandardsUsed = true ∧
  r.gri3Disclosures = true ∧ r.relevantTopicDisclosures = true ∧
  (∀ o ∈ r.omissions, ValidOmission o) ∧ r.contentIndex = true ∧
  r.statementOfUse = true ∧ r.notifiedGRI = true

/-- With-reference has its own index, use-statement and notification requirements;
it must not be mislabeled as in-accordance. -/
def WithReference (r : Report) : Prop :=
  r.contentIndex = true ∧ r.statementOfUse = true ∧ r.notifiedGRI = true

/-- An organizational-details omission is prohibited independently of its reason. -/
theorem general_one_not_omittable : omissionAllowed (.general 1) = false := by decide

/-- Illustrative missing topic-specific data with recovery explanation. -/
def sample : Omission :=
  ⟨.topicSpecific "305-3", .unavailableIncomplete,
    "Supplier records missing; request and complete by next reporting period", true, true, true⟩

/-- Illustrative validation does not certify whether the explanation is adequate. -/
def sampleCheck : Bool := decide (ValidOmission sample)

example : sampleCheck = true := by decide

end GlobalESGLean.Standards.GRI.Foundation

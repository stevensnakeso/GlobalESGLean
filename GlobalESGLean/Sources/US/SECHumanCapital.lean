import GlobalESGLean.Sources.Status.DocumentStatus

/-!
Source: `official_sources/north-america/US/Federal/US_SEC_Human_Capital_2020.pdf`.
SHA-256 `bb5fc248f8c9`; Modernization of Regulation S-K Items 101, 103, and 105, August 2020, U.S. Securities and Exchange Commission; US federal; social and governance dimensions.
This formalization represents the principles-based material human-capital disclosure requirement, not prescribed universal workforce metrics.
-/
namespace GlobalESGLean.Sources.US.SECHumanCapital

/-- Workforce topics a registrant may determine material to understanding its business. -/
inductive WorkforceTopic where
  | workforceSizeAndComposition
  | humanCapitalMeasures
  | attractionAndRetention
  | developmentAndEngagement
  | healthAndSafety
  deriving DecidableEq, Repr

/-- Human-capital reporting evidence represented as source-report attestations. -/
structure Disclosure where
  topicMaterial : Bool
  topicDisclosed : Bool
  measuresUsedToManageBusiness : Bool
  measureDefinitionsProvided : Bool
  deriving DecidableEq, Repr

/-- A material human-capital topic is disclosed under this simplified test. -/
def materialTopicDisclosed (d : Disclosure) : Bool := !d.topicMaterial || d.topicDisclosed

/-- A material measure used to manage the business is accompanied by its definition. -/
def measureExplained (d : Disclosure) : Bool :=
  !d.measuresUsedToManageBusiness || d.measureDefinitionsProvided

/-- The bounded check combines material-topic disclosure and measure explanation. -/
def selectedChecks (d : Disclosure) : Bool := materialTopicDisclosed d && measureExplained d

/-- Illustrative disclosure only; materiality remains issuer- and fact-specific. -/
def illustrativeDisclosure : Disclosure := ⟨true, true, true, true⟩

/-- The illustrative disclosure passes the selected checks. -/
theorem illustrative_checks : selectedChecks illustrativeDisclosure = true := by decide

/-- A material undisclosed topic fails the modeled disclosure check. -/
theorem material_omission_fails : materialTopicDisclosed ⟨true, false, false, false⟩ = false := by decide

/-- Human-capital materiality, appropriate metrics and workforce definitions require human review. -/
def humanAuditItems : List String :=
  ["identify material workforce topics for the registrant", "choose meaningful entity-specific measures", "validate workforce boundaries and methodology", "assess privacy, estimation and year-to-year comparability"]

/-- Source's non-exclusive human-capital topic examples under Item 101(c); no universal metric set. -/
structure DisclosureItem where
  identifier : String
  subject : String
  applicability : String
  deriving DecidableEq, Repr

 def disclosureItemInventory : List DisclosureItem := [
  ⟨"Regulation S-K Item 101(c)(1)(xiii)", "Description of human capital resources", "To the extent material to understanding the registrant's business as a whole"⟩,
  ⟨"Item 101(c)(1)(xiii) example", "Attraction of personnel", "Non-exclusive example; disclose when material"⟩,
  ⟨"Item 101(c)(1)(xiii) example", "Development of personnel", "Non-exclusive example; disclose when material"⟩,
  ⟨"Item 101(c)(1)(xiii) example", "Retention of personnel", "Non-exclusive example; disclose when material"⟩,
  ⟨"Item 101(c)(1)(xiii)", "Human-capital measures or objectives management focuses on in managing the business", "Include material measures or objectives; entity and industry specific"⟩
 ]

 theorem disclosureItemInventory_nonempty : disclosureItemInventory ≠ [] := by decide

/-- Provenance/status record; content access and application are distinct. Human confirmation is pending. -/
def documentStatus : GlobalESGLean.Sources.Status.DocumentStatus :=
  { source := "official_sources/north-america/US/Federal/US_SEC_Human_Capital_2020.pdf",
    textContentAvailable := true, humanConfirmed := false,
    applicabilityStatus := .pendingVerification, verifiedAt := "2026-12-17",
    notes := "effective Regulation S-K requirements; entity-specific materiality applies",
    intervalVerified := false }
example : documentStatus.humanConfirmed = false := by decide
example : documentStatus.textContentAvailable = true := by decide

/-- Current-rule selection is status- and interval-gated; filenames never select rules. -/
def currentApplicable (asOf : Nat) : Bool :=
  GlobalESGLean.Sources.Status.statusAllowsSelection documentStatus asOf
example : currentApplicable 20261217 = false := by decide

end GlobalESGLean.Sources.US.SECHumanCapital

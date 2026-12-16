import GlobalESGLean.Basic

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

end GlobalESGLean.Sources.US.SECHumanCapital

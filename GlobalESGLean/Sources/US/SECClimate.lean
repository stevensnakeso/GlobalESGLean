import GlobalESGLean.Sources.Status.DocumentStatus

/-!
Source: `official_sources/north-america/US/Federal/US_SEC_Climate_Rule_2024.pdf`.
SHA-256 `27cd8b8a09e9`; The Enhancement and Standardization of Climate-Related Disclosures for Investors, Release Nos. 33-11275 / 34-99678, March 2024, U.S. Securities and Exchange Commission; US federal; environmental and governance dimensions.
This selective model emphasizes operative disclosure categories, filer thresholds and phase-in structure. It omits extensive adopting-release discussion and is not a complete compliance engine; thresholds are represented in USD millions and years as bounded natural numbers.
-/
namespace GlobalESGLean.Sources.US.SECClimate

/-- Registrant filer classes used for selected applicability distinctions. -/
inductive FilerClass where
  | largeAccelerated
  | accelerated
  | nonAccelerated
  | smallerReporting
  | emergingGrowth
  deriving DecidableEq, Repr

/-- Selected annual climate-related disclosure attestations. -/
structure Disclosure where
  materialRisksAndImpacts : Bool
  boardAndManagementOversight : Bool
  riskProcesses : Bool
  materialTargetsAndGoals : Bool
  severeWeatherFinancialEffects : Bool
  scope1RequiredAndDisclosed : Bool
  scope2RequiredAndDisclosed : Bool
  deriving DecidableEq, Repr

/-- Applicability inputs for selected emissions disclosure, using USD millions. -/
structure IssuerProfile where
  filer : FilerClass
  nonAffiliateMarketValueUSDm : Nat
  scope1Material : Bool
  scope2Material : Bool
  fiscalYear : Nat
  deriving DecidableEq, Repr

/-- The SEC release defines LAF at $700m or more and AF from $75m to under $700m, subject to additional criteria. -/
def marketValueClassConsistent (p : IssuerProfile) : Prop :=
  match p.filer with
  | .largeAccelerated => 700 ≤ p.nonAffiliateMarketValueUSDm
  | .accelerated => 75 ≤ p.nonAffiliateMarketValueUSDm ∧ p.nonAffiliateMarketValueUSDm < 700
  | .nonAccelerated => True
  | .smallerReporting => True
  | .emergingGrowth => True

/-- LAFs and non-exempt AFs disclose material Scope 1 and/or Scope 2 emissions. -/
def emissionsDisclosureApplicable (p : IssuerProfile) : Bool :=
  (p.filer == .largeAccelerated || p.filer == .accelerated) && (p.scope1Material || p.scope2Material)

/-- A filing covers the selected financial disclosure categories and any applicable material scopes. -/
def selectedChecks (p : IssuerProfile) (d : Disclosure) : Bool :=
  d.materialRisksAndImpacts && d.boardAndManagementOversight && d.riskProcesses &&
  d.materialTargetsAndGoals && d.severeWeatherFinancialEffects &&
  (!emissionsDisclosureApplicable p || ((!p.scope1Material || d.scope1RequiredAndDisclosed) &&
    (!p.scope2Material || d.scope2RequiredAndDisclosed)))

/-- Selected phase-in offsets measured in fiscal years; exact calendar dates vary by filer and provision. -/
def limitedAssuranceOffset : Nat := 3
/-- Reasonable assurance phase-in offset for AF emissions attestation. -/
def reasonableAssuranceOffset : Nat := 7

/-- Limited assurance begins at the third fiscal year after the emissions-disclosure compliance date. -/
def limitedAssuranceDue (complianceYear : Nat) : Nat := complianceYear + limitedAssuranceOffset
/-- Reasonable assurance begins at the seventh fiscal year after the emissions-disclosure compliance date. -/
def reasonableAssuranceDue (complianceYear : Nat) : Nat := complianceYear + reasonableAssuranceOffset

/-- The reasonable-assurance phase-in does not precede the limited-assurance phase-in. -/
theorem assurance_phase_in_order (y : Nat) : limitedAssuranceDue y ≤ reasonableAssuranceDue y := by
  simp [limitedAssuranceDue, reasonableAssuranceDue, limitedAssuranceOffset, reasonableAssuranceOffset]

/-- Illustrative large accelerated filer with material Scope 1 and Scope 2 emissions. -/
def illustrativeProfile : IssuerProfile := ⟨.largeAccelerated, 900, true, true, 2028⟩
/-- Illustrative disclosure attestations only. -/
def illustrativeDisclosure : Disclosure := ⟨true, true, true, true, true, true, true⟩
/-- The illustrative profile triggers selected emissions disclosure. -/
theorem illustrative_emissions_applicable : emissionsDisclosureApplicable illustrativeProfile = true := by decide
/-- The illustrative disclosure passes the selected checks. -/
theorem illustrative_checks : selectedChecks illustrativeProfile illustrativeDisclosure = true := by decide

/-- Materiality, exact compliance dates, thresholds' additional statutory conditions and financial statement judgments require review. -/
def humanAuditItems : List String :=
  ["materiality of climate risks, targets and Scope 1/2 emissions", "issuer-specific filer status and exemptions", "operative compliance-year calendar and transition provisions", "financial statement weather-related cost thresholds and de minimis rules", "attestation scope, assurance level and assurance-provider independence"]

/-- Complete Subpart 1500 inventory (subjects summarized from adopted rule text). -/
structure DisclosureItem where
  identifier : String
  subject : String
  applicability : String
  deriving DecidableEq, Repr

 def disclosureItemInventory : List DisclosureItem := [
  ⟨"Item 1500", "Definitions of climate-related risks and opportunities", "Definitions apply throughout Subpart 1500"⟩,
  ⟨"Item 1501", "Governance: board oversight and management role", "Registrants; disclose material climate-risk governance"⟩,
  ⟨"Item 1502(a)", "Material climate-related risks and time horizons", "Risks reasonably likely to materially affect business, results, or financial condition"⟩,
  ⟨"Item 1502(b)", "Material impacts on strategy, business model, and outlook", "If material climate-related risks identified"⟩,
  ⟨"Item 1502(c)", "Expenditures and financial-estimate impacts of mitigation or adaptation", "If mitigation or adaptation activities undertaken"⟩,
  ⟨"Item 1502(e)", "Transition plan and implementation updates", "If registrant adopts a transition plan for a material transition risk"⟩,
  ⟨"Item 1502(f)", "Scenario analysis disclosures", "If scenario analysis is used and indicates reasonably likely material impact"⟩,
  ⟨"Item 1502(g)", "Internal carbon price", "If material to evaluating or managing a material climate risk"⟩,
  ⟨"Item 1503", "Processes for identifying, assessing, and managing climate risks; integration with overall risk management", "If registrant has material climate-related risks"⟩,
  ⟨"Item 1504", "Material climate-related targets and goals, progress, expenditures, and financial impacts", "If target or goal has materially affected or is reasonably likely to materially affect business, results, or financial condition"⟩,
  ⟨"Item 1505", "Scope 1 and Scope 2 greenhouse-gas emissions metrics", "LAFs and non-exempt AFs when emissions are material"⟩,
  ⟨"Item 1506", "Attestation report on Scope 1 and Scope 2 emissions disclosure", "LAF/AF registrants required to report emissions; phased assurance"⟩,
  ⟨"Item 1507", "Safe harbor for certain climate disclosures", "Forward-looking disclosures under Items 1502(e)-(g) and 1504, subject to exceptions"⟩,
  ⟨"Item 1508", "Interactive data (Inline XBRL) tagging", "Climate disclosures required by Items 1500-1507"⟩,
  ⟨"Form 10-K / 10-Q", "Domestic filing placement and quarterly update structure", "Subpart 1500 disclosures generally in Form 10-K; Scope 1/2 metrics may be in second-quarter Form 10-Q or amendment"⟩,
  ⟨"Form 20-F", "Foreign private issuer annual-report placement", "FPIs provide Subpart 1500 disclosures in Form 20-F or amendment as specified"⟩
 ]

 theorem disclosureItemInventory_nonempty : disclosureItemInventory ≠ [] := by decide


/-- Provenance/status record; content access and application are distinct. Human confirmation is pending. -/
def documentStatus : GlobalESGLean.Sources.Status.DocumentStatus :=
  { source := "official_sources/north-america/US/Federal/US_SEC_Climate_Rule_2024.pdf",
    textContentAvailable := true, humanConfirmed := false,
    applicabilityStatus := .pendingVerification, verifiedAt := "2026-12-17",
    notes := "operative rule subject to current litigation; verify per reporting year",
    intervalVerified := false }
example : documentStatus.humanConfirmed = false := by decide
example : documentStatus.textContentAvailable = true := by decide

/-- Current-rule selection is status- and interval-gated; filenames never select rules. -/
def currentApplicable (asOf : Nat) : Bool :=
  GlobalESGLean.Sources.Status.statusAllowsSelection documentStatus asOf
example : currentApplicable 20261217 = false := by decide


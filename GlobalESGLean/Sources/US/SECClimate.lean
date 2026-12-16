import GlobalESGLean.Basic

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

end GlobalESGLean.Sources.US.SECClimate

import GlobalESGLean.Sources.HK.AppendixC2History2024

/-!
Hong Kong source formalization.
Source: `official_sources/asia-pacific/HK/HKEX_Appendix_C2_Rulebook_Current_en.html`.
SHA-256: `27fbcd7c45e0`; HKEX Listing Rules Appendix C2, current English snapshot.
Issuing body: Hong Kong Exchanges and Clearing Limited; jurisdiction: Hong Kong.
Dimensions: environmental, social and governance. Bounded model; consult live rulebook/amendments for applicability.
-/
namespace GlobalESGLean.Sources.HK.AppendixC2

/-- Issuer category used for the climate phase-in abstraction. -/
inductive IssuerClass where
  | largeCap
  | other
  deriving DecidableEq, Repr

/-- Calendar-year label for the financial year beginning date. -/
abbrev ReportingYear := Nat

/-- Climate inventory with emissions in integer tCO₂e and selected evidence flags. -/
structure ClimateDisclosure where
  yearBeginning : ReportingYear
  issuerClass : IssuerClass
  scope1TCO2e : Nat
  scope2TCO2e : Nat
  scope3TCO2e : Nat
  governanceDisclosed : Bool
  strategyDisclosed : Bool
  riskProcessDisclosed : Bool
  metricsTargetsDisclosed : Bool
  deriving DecidableEq, Repr

/-- Scope 1 and Scope 2 disclosures apply to financial years beginning in 2025 or later. -/
def scope12Mandatory (d : ClimateDisclosure) : Prop := 2025 ≤ d.yearBeginning

/-- Large-cap issuers enter the mandatory new climate disclosure phase from 2026. -/
def largeCapClimateMandatory (d : ClimateDisclosure) : Prop :=
  d.issuerClass = .largeCap ∧ 2026 ≤ d.yearBeginning

/-- Whether the four core climate disclosure pillars have all been attested. -/
def pillarsAttested (d : ClimateDisclosure) : Bool :=
  d.governanceDisclosed && d.strategyDisclosed && d.riskProcessDisclosed && d.metricsTargetsDisclosed

/-- Total emissions across scopes, in tCO₂e; the sum is a simplified presentation measure. -/
def totalEmissions (d : ClimateDisclosure) : Nat := d.scope1TCO2e + d.scope2TCO2e + d.scope3TCO2e

/-- A newer-year result follows from the stated 2025 Scope 1/2 start date. -/
theorem year_2026_scope12_mandatory (d : ClimateDisclosure) (h : d.yearBeginning = 2026) : scope12Mandatory d := by
  simp [scope12Mandatory, h]

/-- Illustrative synthetic disclosure, not issuer data. -/
def sample : ClimateDisclosure :=
  { yearBeginning := 2026, issuerClass := .largeCap, scope1TCO2e := 20, scope2TCO2e := 30,
    scope3TCO2e := 100, governanceDisclosed := true, strategyDisclosed := true,
    riskProcessDisclosed := true, metricsTargetsDisclosed := true }

/-- The illustrative disclosure has the four pillars attested. -/
theorem sample_pillars : pillarsAttested sample = true := by decide

/-- The phase-in dates are orientation only; the exact paragraph, category and relief govern. -/
def interpretationNote : String := "Check applicable Appendix C2 paragraphs, issuer classification, relief and amendments."


/-- Same issuer keyed across historical/current C2 text; values are illustrative attestations. -/
def crossPeriodIssuer : String := "synthetic-HK-issuer-01"
/-- The historical/current switch is explicit, and does not infer legal applicability for later periods. -/
def versionForCalendarYear (year : Nat) : String :=
  if year ≤ 2024 then "historical-through-2024" else "current-snapshot"
example : versionForCalendarYear 2024 = "historical-through-2024" := by decide
example : versionForCalendarYear 2025 = "current-snapshot" := by decide
example : crossPeriodIssuer = GlobalESGLean.Sources.HK.AppendixC2History2024.syntheticIssuer := by rfl

/-- Fixed synthetic issuer facts shared across historical and current-period evaluations. -/
def crossPeriodDisclosure (year : Nat) : ClimateDisclosure := { sample with yearBeginning := year }

/-- Cross-period result carries the applicable snapshot, computed rule result and basis. -/
structure CrossPeriodResult where
  version : String
  snapshotContainsYear : Bool
  scope12Required : Option Bool
  basis : String
  deriving DecidableEq, Repr

 /-- Snapshot interval and clause requirement are independent: pre-current historical evidence is missing, so requirement is unknown (`none`). -/
def evaluateCrossPeriod (year : Nat) : CrossPeriodResult :=
  if year ≤ 2024 then
    { version := "historical-through-2024", snapshotContainsYear := 2023 ≤ year && year ≤ 2024,
      scope12Required := none,
      basis := "unknown (historical clause evidence not modeled); historical Appendix C2 snapshot retained, no mandate inferred" }
  else
    { version := "current-snapshot", snapshotContainsYear := true,
      scope12Required := some (decide (2025 ≤ (crossPeriodDisclosure year).yearBeginning)),
      basis := "Current Appendix C2: Scope 1 and Scope 2 mandatory for FY beginning 2025 or later" }

example : evaluateCrossPeriod 2000 = ⟨"historical-through-2024", false, none, "unknown (historical clause evidence not modeled); historical Appendix C2 snapshot retained, no mandate inferred"⟩ := by decide
example : evaluateCrossPeriod 2023 = ⟨"historical-through-2024", true, none, "unknown (historical clause evidence not modeled); historical Appendix C2 snapshot retained, no mandate inferred"⟩ := by decide
example : evaluateCrossPeriod 2024 = ⟨"historical-through-2024", true, none, "unknown (historical clause evidence not modeled); historical Appendix C2 snapshot retained, no mandate inferred"⟩ := by decide
example : evaluateCrossPeriod 2025 = ⟨"current-snapshot", true, some true, "Current Appendix C2: Scope 1 and Scope 2 mandatory for FY beginning 2025 or later"⟩ := by decide


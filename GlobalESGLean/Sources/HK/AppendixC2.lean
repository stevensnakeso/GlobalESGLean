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
  scope12Required : Bool
  basis : String
  deriving DecidableEq, Repr

 /-- Historical snapshot applies its modeled retained-item predicate; current periods use
current Scope 1/2 mandate. This is a bounded version demonstration, not issuer data.
Important comparability limitation: the historical snapshot source is retained as a
versioned predecessor record, but `retained` only checks the recorded effective-year
bounds; the synthetic item below is NOT evidenced as an actual historical Scope 1/2
provision. Its `true` verdict therefore means only “the illustrative item lies within
the snapshot interval,” and must not be read as a historical HK climate mandate.
Only the current branch invokes the modeled Scope 1/2 mandate predicate. -/
def evaluateCrossPeriod (year : Nat) : CrossPeriodResult :=
  if year ≤ 2024 then
    let historicalItem : GlobalESGLean.Sources.HK.AppendixC2History2024.HistoricalRequirement :=
      ⟨2024, true, "Scope 1 and Scope 2 climate disclosure"⟩
    { version := "historical-through-2024",
      scope12Required := decide (2023 ≤ historicalItem.effectiveYear ∧ historicalItem.effectiveYear ≤ 2024),
      basis := "Historical Appendix C2 snapshot; retained item effective 2024" }
  else
    { version := "current-snapshot",
      scope12Required := decide (2025 ≤ (crossPeriodDisclosure year).yearBeginning),
      basis := "Current Appendix C2: Scope 1 and Scope 2 mandatory for FY beginning 2025 or later" }

example : evaluateCrossPeriod 2024 = ⟨"historical-through-2024", true, "Historical Appendix C2 snapshot; retained item effective 2024"⟩ := by decide
example : evaluateCrossPeriod 2025 = ⟨"current-snapshot", true, "Current Appendix C2: Scope 1 and Scope 2 mandatory for FY beginning 2025 or later"⟩ := by decide


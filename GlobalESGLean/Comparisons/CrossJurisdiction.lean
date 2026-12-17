import GlobalESGLean.Basic
import GlobalESGLean.Comparisons.Fields

/-!
# Conservative cross-jurisdiction comparison

This module compares only distinctions explicitly supported by archived source
texts. It does not claim equivalence of legal scope, denominator, phase-in, or
compliance. Source paths and SHA-256 prefixes below identify the relied-on
editions; paragraph/page references are to those texts.
-/
namespace GlobalESGLean.Comparisons.CrossJurisdiction

/-- Trigger categories distinguish the stated basis of applicability; no common
threshold or equivalence is implied. -/
inductive TriggerType where
  | marketCapitalizationRank
  | annualScope12Emissions
  | averageEmployeeCount
  | reportingPeriodPhaseIn
  deriving DecidableEq, Repr

/-- A deliberately small metadata record for a source-described trigger. -/
structure Applicability where
  jurisdiction : String
  trigger : TriggerType
  citation : String
  deriving DecidableEq, Repr

/-- India BRSR (2021 circular, SHA-256 `573d7f29c75b`), official source
`official_sources/asia-pacific/IN/India_SEBI_BRSR_Circular_2021.pdf`, §7 p.2:
top 1,000 listed companies by market capitalization, mandatory from FY2022–23;
FY2021–22 voluntary. -/
def indiaBRSR : Applicability := ⟨"India", .marketCapitalizationRank,
  "SEBI BRSR Circular 2021 §7 p.2; official_sources/asia-pacific/IN/India_SEBI_BRSR_Circular_2021.pdf (SHA-256 573d7f29c75b)"⟩

/-- UAE MOCCAE reporting threshold as described by the ADX Guidance (2025,
SHA-256 `689db635c0a5`), §UAE Cabinet Resolution No. (67) of 2024 p.13:
Source: `official_sources/middle-east/AE/ADX_ESG_Disclosure_Guidance_2025_en.pdf`.
500,000 mtCO₂e or more annually across Scopes 1 and 2. This is not ADX listing
applicability. -/
def uaeMOCCAE : Applicability := ⟨"UAE / MOCCAE", .annualScope12Emissions,
  "ADX ESG Disclosure Guidance 2025, UAE Cabinet Resolution No. (67) table p.13; official_sources/middle-east/AE/ADX_ESG_Disclosure_Guidance_2025_en.pdf (SHA-256 689db635c0a5)"⟩

/-- ESRS base Appendix C (2023/2772 consolidated reference, SHA-256
`a98a3351d1ba`), E1-6 phase-in table p.38: undertakings/groups not exceeding Source: `official_sources/europe/EU/history/ESRS_consolidated_2025-01-01_en.pdf`.
750 average employees may omit Scope 3 and total GHG datapoints for the first
year; the stated Article 5 cohorts have a three-year allowance. This is a
selected phase-in, not a complete CSRD population test. -/
def esrsE1PhaseIn : Applicability := ⟨"EU / ESRS", .averageEmployeeCount,
  "Commission Delegated Regulation (EU) 2023/2772, consolidated 2025-01-01, Appendix C E1-6 p.38; official_sources/europe/EU/history/ESRS_consolidated_2025-01-01_en.pdf (SHA-256 a98a3351d1ba)"⟩

/-- Classification of the three selected applicability bases, source locations
in the definitions above. -/
def rankBased (a : Applicability) : Prop := a.trigger = .marketCapitalizationRank
def emissionsBased (a : Applicability) : Prop := a.trigger = .annualScope12Emissions
def sizeBased (a : Applicability) : Prop := a.trigger = .averageEmployeeCount

example : rankBased indiaBRSR := by unfold rankBased indiaBRSR; decide
example : emissionsBased uaeMOCCAE := by unfold emissionsBased uaeMOCCAE; decide
example : sizeBased esrsE1PhaseIn := by unfold sizeBased esrsE1PhaseIn; decide

/-- The selected trigger labels are pairwise distinct. This is only a fact about
our declared taxonomy, not a theorem about legal equivalence or effect. -/
theorem india_uae_trigger_labels_differ : indiaBRSR.trigger ≠ uaeMOCCAE.trigger := by decide
theorem uae_esrs_trigger_labels_differ : uaeMOCCAE.trigger ≠ esrsE1PhaseIn.trigger := by decide

/-- Denominator kinds as literally supported by reviewed texts; an optional
selected operational metric is not interchangeable with a prescribed revenue
unit. -/
inductive IntensityDenominator where
  | rupeeTurnover
  | netRevenueMonetaryUnit
  | companySelectedScalingFactor
  | operationalUnitWithNormalization
  deriving DecidableEq, Repr

/-- Source-grounded description of intensity-denominator provisions. We avoid
encoding a common multiplier because the texts do not establish one. -/
structure IntensityConvention where
  jurisdiction : String
  denominator : IntensityDenominator
  citation : String
  deriving DecidableEq, Repr

/-- India BRSR format 2021 (SHA-256 `056f2e33aed0`), Essential Indicators Q6
Source: `official_sources/asia-pacific/IN/India_SEBI_BRSR_Format_2021.pdf`.
p.20: Scope 1+2 emissions per rupee of turnover; an optional separate intensity
may use an entity-selected relevant metric. The listed format does not specify
INR crore scaling or a zero-denominator rule. -/
def indiaIntensity : IntensityConvention := ⟨"India BRSR", .rupeeTurnover,
  "SEBI BRSR Format 2021, Essential Indicators Q6 p.20; official_sources/asia-pacific/IN/India_SEBI_BRSR_Format_2021.pdf (SHA-256 056f2e33aed0)"⟩

/-- ESRS E1-6 §§53–55 and AR53(b)–(e), AR54 (consolidated reference SHA-256
`a98a3351d1ba` = official_sources/europe/EU/history/ESRS_consolidated_2025-01-01_en.pdf,
pp.117–118): total emissions per net revenue, expressed in Source: `official_sources/europe/EU/history/ESRS_consolidated_2025-01-01_en.pdf`.
metric tonnes CO₂eq and monetary units (e.g. Euros), with location- and market-
based results. The text says monetary units, not a mandatory per-million-EUR
scale, and supplies no zero-revenue convention. -/
def esrsIntensity : IntensityConvention := ⟨"EU / ESRS E1", .netRevenueMonetaryUnit,
  "Commission Delegated Regulation (EU) 2023/2772, E1-6 §§53–55, AR53(b)–(e), AR54 pp.117–118; official_sources/europe/EU/history/ESRS_consolidated_2025-01-01_en.pdf (SHA-256 a98a3351d1ba)"⟩

/-- ADX Guidance 2025 (SHA-256 `689db635c0a5`), E8.1–E8.2 p.24: emissions per
Source: `official_sources/middle-east/AE/ADX_ESG_Disclosure_Guidance_2025_en.pdf`.
output scaling factor; scaling factors are set by the reporting company, with
examples including revenue, sales, production, headcount, or floor space. -/
def adxIntensity : IntensityConvention := ⟨"ADX", .companySelectedScalingFactor,
  "ADX ESG Disclosure Guidance 2025, E8.1–E8.2 p.24; official_sources/middle-east/AE/ADX_ESG_Disclosure_Guidance_2025_en.pdf (SHA-256 689db635c0a5)"⟩

/-- HK building guide 2026 (SHA-256 `36888642f6f0`), §VI “Use of Ratio
Source: `official_sources/asia-pacific/HK/HK_GHG_Buildings_Accounting_Guidelines_2026.pdf`.
Indicators” p.12: if ratios are used, normalization must be described; GFA is
recommended if floor area is used. The guide does not prescribe an intensity
ratio or a universal floor-area denominator. -/
def hkBuildingIntensity : IntensityConvention := ⟨"Hong Kong building guide", .operationalUnitWithNormalization,
  "HK GHG Buildings Accounting Guidelines 2026, §VI ‘Use of Ratio Indicators’ p.12; official_sources/asia-pacific/HK/HK_GHG_Buildings_Accounting_Guidelines_2026.pdf (SHA-256 36888642f6f0)"⟩

example : indiaIntensity.denominator = .rupeeTurnover := by decide
example : esrsIntensity.denominator = .netRevenueMonetaryUnit := by decide
example : adxIntensity.denominator = .companySelectedScalingFactor := by decide
example : hkBuildingIntensity.denominator = .operationalUnitWithNormalization := by decide

/-- Selected scope-coverage source labels. The values record only whether the
cited source requires/recommends minimum Scope 1+2 reporting as modeled here;
they do not claim identical scope definitions or reporting populations. -/
structure ScopeCoverage where
  jurisdiction : String
  mandatoryScope12 : Bool
  scope3Treatment : String
  citation : String
  deriving DecidableEq, Repr

/-- BRSR 2021 circular §4 p.1: essential indicators mandatory, leadership
voluntary; Format 2021 Essential Q6 p.20 requires Scope 1 and Scope 2 emissions.
Scope 3 appears separately in Leadership Q4 p.24. -/
def indiaScopes : ScopeCoverage := ⟨"India BRSR", true, "Scope 3 disclosed separately under leadership indicators",
  "SEBI BRSR Circular 2021 §4 p.1; official_sources/asia-pacific/IN/India_SEBI_BRSR_Circular_2021.pdf (SHA-256 573d7f29c75b)" ++
  " | SEBI BRSR Format 2021 Essential Q6 p.20 and Leadership Q4 p.24; official_sources/asia-pacific/IN/India_SEBI_BRSR_Format_2021.pdf (SHA-256 056f2e33aed0)"⟩

/-- Current HKEX Appendix C2 (HTML SHA-256 `27fbcd7c45e0`), Part D ¶¶16–18:
Source: `official_sources/asia-pacific/HK/HKEX_Appendix_C2_Rulebook_Current_en.html`.
Scope 1 and Scope 2 are mandatory under ¶17, subject to ¶17; other Part D
climate disclosures are generally encouraged under ¶16. -/
def hkexScopes : ScopeCoverage := ⟨"Hong Kong / HKEX", true, "Scope 3 not asserted mandatory by this selected rule",
  "HKEX Listing Rules Appendix C2, Part D ¶¶16–18; official_sources/asia-pacific/HK/HKEX_Appendix_C2_Rulebook_Current_en.html (SHA-256 27fbcd7c45e0)"⟩

/-- GHG Protocol Corporate Standard (SHA-256 `cfcda4dd20a0`), Chapter 4 p.25:
Source: `official_sources/global/GHG_Protocol/GHG_Protocol_Corporate_Standard.pdf`.
companies shall account and report on Scope 1 and 2 at a minimum; Scope 3 is an
optional reporting category in this standard. This is global standard guidance,
not a jurisdictional mandate. -/
def ghgProtocolScopes : ScopeCoverage := ⟨"GHG Protocol", true, "Scope 3 optional in the Corporate Standard",
  "GHG Protocol Corporate Standard, Chapter 4 p.25; official_sources/global/GHG_Protocol/GHG_Protocol_Corporate_Standard.pdf (SHA-256 cfcda4dd20a0)"⟩

example : indiaScopes.mandatoryScope12 = true := by decide
example : hkexScopes.mandatoryScope12 = true := by decide
example : ghgProtocolScopes.mandatoryScope12 = true := by decide

/-- Structured source strength separates jurisdictional mandates from a standard's
    internal reporting baseline and from recommendations. -/
inductive ConstraintSource where
  | jurisdictionLaw
  | standardInternal
  | recommendation
  deriving DecidableEq, Repr
inductive RequirementStrength where
  | mandatory | recommended | voluntary | phaseIn
  deriving DecidableEq, Repr
structure ScopeRequirement where
  source : ConstraintSource
  strength : RequirementStrength
  conditions : List String
  deriving DecidableEq, Repr
inductive Scope3Rule where
  | conditionallyMandatory (trigger : String) (exception : Option String)
  | voluntary
  | omittedByRelief (periods : Nat)
  | unmodeled (reason : String)
  deriving DecidableEq, Repr
structure ScopeRuleModel where
  sourceId : String
  scope12 : ScopeRequirement
  scope3 : Scope3Rule
  deriving DecidableEq, Repr

/-- Source text does not justify collapsing the differing standards into a common
    applicability rule. Preserve an explicit limitation reason. -/
def scopeRulesComparable (a b : ScopeRuleModel) : Option String :=
  if a.scope12.source != b.scope12.source || a.scope12.conditions != b.scope12.conditions then
    some "Constraint sources or applicability conditions differ; align population before comparison."
  else if a.scope3 != b.scope3 then
    some "Scope 3 trigger, exception, or phase-in treatment differs."
  else none

example : (scopeRulesComparable
  { sourceId := "BRSR", scope12 := ⟨.jurisdictionLaw, .mandatory, ["listed entity"]⟩,
    scope3 := .voluntary }
  { sourceId := "GHG Protocol", scope12 := ⟨.standardInternal, .mandatory, []⟩,
    scope3 := .voluntary }).isSome = true := by decide

/-- A cross-jurisdiction result carries the one shared seven-field schema. A
`fieldsConsistent` result means metadata matches only; equivalence requires a
separate proof over a stated common input domain. -/
structure StructuredComparison where
  left : GlobalESGLean.Comparisons.ComparisonFields
  right : GlobalESGLean.Comparisons.ComparisonFields
  verdict : GlobalESGLean.Comparisons.FieldVerdict
  deriving DecidableEq, Repr

def compareStructured (left right : GlobalESGLean.Comparisons.ComparisonFields) : StructuredComparison :=
  ⟨left, right, GlobalESGLean.Comparisons.compareFields left right⟩

/-- Structured comparison cannot manufacture a proof: matching fully modeled
fields yields only `fieldsConsistent`, never `ruleEquivalenceProven`. -/
def completeBRSRFields : GlobalESGLean.Comparisons.ComparisonFields :=
  ⟨some "listed entity", some "top 1000 by market capitalization", some "FY2022-23 onward",
    some "SEBI BRSR Circular 2021 §7", some "mandatory", some "Scope 3 leadership indicator",
    some "FY2021-22 voluntary transition"⟩
example : (compareStructured completeBRSRFields completeBRSRFields).verdict =
    .fieldsConsistent := by decide
example : (compareStructured
  { completeBRSRFields with applicability := none } completeBRSRFields).verdict =
    .notComparable "applicability conditions are missing" := by decide

/- The legacy trigger, denominator, and coverage records above are narrow source
facts, not alternate comparison schemas: they omit one or more of the seven shared
fields and therefore cannot themselves yield a comparison verdict. -/

end GlobalESGLean.Comparisons.CrossJurisdiction

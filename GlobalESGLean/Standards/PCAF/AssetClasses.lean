import GlobalESGLean.Standards.PCAF.PartA

/-!
# PCAF Part A asset-class methods and data quality

Provenance: `official_sources/global/PCAF/PCAF_Global_GHG_Accounting_Standard_PartA_Second_Edition_2022.pdf`
SHA256 prefix: `ca60a5d6b417`. Partnership for Carbon Accounting Financials (PCAF),
Global GHG Accounting and Reporting Standard, Second Edition (2022).

This companion module records the seven Chapter 5 asset classes, their principal
hierarchy options, and the 1 (highest)–5 (lowest) data-quality semantics. It is a
bounded representation of the normative hierarchy, not an implementation of every
sector equation, emissions factor, assurance rule, or Annex 10.1 sub-option.
-/

namespace GlobalESGLean.Standards.PCAF.AssetClasses

/-- Chapter 5 asset classes (the source combines listed equity and corporate bonds). -/
inductive AssetClass where
  | listedEquityAndCorporateBonds
  | businessLoansAndUnlistedEquity
  | projectFinance
  | commercialRealEstate
  | mortgages
  | motorVehicleLoans
  | sovereignDebt
  deriving DecidableEq, Repr

/-- PCAF data-quality score: 1 is highest quality and 5 is lowest. -/
inductive DataQualityScore where
  | score1 | score2 | score3 | score4 | score5
  deriving DecidableEq, Repr

/-- Numeric order used for comparisons and portfolio summaries. -/
def DataQualityScore.value : DataQualityScore → Nat
  | .score1 => 1 | .score2 => 2 | .score3 => 3 | .score4 => 4 | .score5 => 5

/-- A score is always in the source's inclusive 1–5 range. -/
def validScore (s : DataQualityScore) : Prop := 1 ≤ s.value ∧ s.value ≤ 5

example : (DataQualityScore.score1.value = 1 ∧ DataQualityScore.score5.value = 5) := by decide

/-- Coarse source hierarchy options. Suffixes such as 1a/1b and 3a/3b are
    intentionally represented by the method family; detailed equations remain qualitative. -/
inductive DataOption where
  | verifiedGHG
  | unverifiedGHG
  | primaryActivity
  | sectorAverageEmissions
  | sectorAverageRevenue
  | sectorAverageAssets
  | proxyOrEstimated
  deriving DecidableEq, Repr

/-- Estimation choice used when entity/project measurements are unavailable. -/
inductive EstimationMethod where
  | primaryData
  | supplierOrSectorAverage
  | proxy
  deriving DecidableEq, Repr

/-- Applicability of the principal data options by Chapter 5 asset class.
    This captures availability families, not a claim that every portfolio contains each input. -/
def applies (a : AssetClass) (o : DataOption) : Bool :=
  match a with
  | .listedEquityAndCorporateBonds =>
      o == .verifiedGHG || o == .unverifiedGHG || o == .primaryActivity ||
      o == .sectorAverageEmissions || o == .sectorAverageRevenue || o == .proxyOrEstimated
  | .businessLoansAndUnlistedEquity =>
      o == .verifiedGHG || o == .unverifiedGHG || o == .primaryActivity ||
      o == .sectorAverageEmissions || o == .sectorAverageRevenue || o == .proxyOrEstimated
  | .projectFinance =>
      o == .verifiedGHG || o == .unverifiedGHG || o == .primaryActivity ||
      o == .sectorAverageEmissions || o == .sectorAverageRevenue ||
      o == .sectorAverageAssets || o == .proxyOrEstimated
  | .commercialRealEstate =>
      o == .verifiedGHG || o == .unverifiedGHG || o == .primaryActivity ||
      o == .sectorAverageEmissions || o == .sectorAverageAssets || o == .proxyOrEstimated
  | .mortgages =>
      o == .verifiedGHG || o == .unverifiedGHG || o == .primaryActivity ||
      o == .sectorAverageEmissions || o == .sectorAverageAssets || o == .proxyOrEstimated
  | .motorVehicleLoans =>
      o == .verifiedGHG || o == .unverifiedGHG || o == .primaryActivity ||
      o == .sectorAverageEmissions || o == .sectorAverageRevenue || o == .proxyOrEstimated
  | .sovereignDebt =>
      o == .verifiedGHG || o == .unverifiedGHG || o == .primaryActivity ||
      o == .sectorAverageEmissions || o == .sectorAverageRevenue || o == .proxyOrEstimated

structure DataQualityRecord where
  tier : DataOption
  score : DataQualityScore
  deriving DecidableEq, Repr

/-- A record uses an option modeled for the class. The exact Annex 10.1 mapping
    between each option/sub-option and score is intentionally not asserted. -/
def recordApplies (a : AssetClass) (r : DataQualityRecord) : Bool := applies a r.tier

/-- Whether an estimation method is a permitted fallback family for an asset class.
    PCAF requires the best available data; this predicate does not authenticate evidence. -/
def estimationApplies (_a : AssetClass) (_m : EstimationMethod) : Bool := true

structure CoverageEntry where
  assetClass : AssetClass
  modeled : Bool
  note : String
  deriving DecidableEq, Repr

/-- Coverage matrix: all seven source classes are represented at hierarchy-family level. -/
def coverageMatrix : List CoverageEntry := [
  ⟨.listedEquityAndCorporateBonds, true, "Verified/unverified GHG, primary activity, sector averages"⟩,
  ⟨.businessLoansAndUnlistedEquity, true, "Verified/unverified GHG, primary activity, sector averages"⟩,
  ⟨.projectFinance, true, "Project GHG, activity, sector revenue/assets options"⟩,
  ⟨.commercialRealEstate, true, "Building GHG/activity and sector asset proxies"⟩,
  ⟨.mortgages, true, "Residential energy/activity and sector proxy families"⟩,
  ⟨.motorVehicleLoans, true, "Vehicle activity and sector-average families"⟩,
  ⟨.sovereignDebt, true, "Sovereign GHG/activity and sector-average families"⟩
]

def modeledCount : Nat := (coverageMatrix.filter (fun e => e.modeled)).length

def allModeled : Bool := coverageMatrix.all (fun e => e.modeled)

example : modeledCount = 7 := by decide
example : allModeled = true := by decide
example : applies .projectFinance .sectorAverageAssets = true := by decide
example : applies .mortgages .sectorAverageRevenue = false := by decide

/-! Honest limitations: exact option-to-score mappings, sector-specific equations,
    data-year alignment, Scope 3 inclusion, and assurance/documentary evidence are
    deliberately left for future modules and must be audited against Annex 10.1. -/

end GlobalESGLean.Standards.PCAF.AssetClasses

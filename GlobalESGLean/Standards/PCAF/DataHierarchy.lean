import GlobalESGLean.Standards.PCAF.AssetClasses

/-!
PCAF Part A (2022), Annex 10.1, Tables 10.1-1–10.1-7, printed pp. 141–148.
Option-to-score mapping and attestation of qualitative estimation guidance.

Verification status (layout-preserving source audit, 2026-12-16): Tables
10.1-1 (listed equity/corporate bonds), 10.1-2 (business loans and unlisted
equity), 10.1-3 (project finance), 10.1-4 (CRE), 10.1-5 (mortgages),
10.1-6 (motor vehicle loans) and 10.1-7 (sovereign debt) were verified
against the source tables; option-to-score assignments are transcribed below.
-/
namespace GlobalESGLean.Standards.PCAF.DataHierarchy
open GlobalESGLean.Standards.PCAF.AssetClasses
inductive DataOption where
  | option1a | option1b | option2a | option2b | option3 | option3a | option3b | option3c
  deriving DecidableEq, Repr

/-- Exact source-listed score, where this abbreviated transcription has mapped it. -/
def scoreFor (a : AssetClass) (o : DataOption) : Option DataQualityScore :=
  match a, o with
  | .listedEquityAndCorporateBonds, .option1a => some .score1
  | .listedEquityAndCorporateBonds, .option1b => some .score2
  | .listedEquityAndCorporateBonds, .option2a => some .score3
  | .listedEquityAndCorporateBonds, .option2b => some .score3
  | .listedEquityAndCorporateBonds, .option3a => some .score4
  | .listedEquityAndCorporateBonds, .option3b => some .score5
  | .listedEquityAndCorporateBonds, .option3c => some .score5
  | .businessLoansAndUnlistedEquity, .option1a => some .score1
  | .businessLoansAndUnlistedEquity, .option1b => some .score2
  | .businessLoansAndUnlistedEquity, .option2a => some .score3
  | .businessLoansAndUnlistedEquity, .option2b => some .score3
  | .businessLoansAndUnlistedEquity, .option3a => some .score4
  | .businessLoansAndUnlistedEquity, .option3b => some .score5
  | .businessLoansAndUnlistedEquity, .option3c => some .score5
  | .projectFinance, .option1a => some .score1
  | .projectFinance, .option1b => some .score2
  | .projectFinance, .option2a => some .score3
  | .projectFinance, .option2b => some .score3
  | .projectFinance, .option3a => some .score4
  | .projectFinance, .option3b => some .score5
  | .projectFinance, .option3c => some .score5
  | .commercialRealEstate, .option1a => some .score1
  | .commercialRealEstate, .option1b => some .score2
  | .commercialRealEstate, .option2a => some .score3
  | .commercialRealEstate, .option2b => some .score4
  | .commercialRealEstate, .option3 => some .score5
  | .mortgages, .option1a => some .score1
  | .mortgages, .option1b => some .score2
  | .mortgages, .option2a => some .score3
  | .mortgages, .option2b => some .score4
  | .mortgages, .option3 => some .score5
  | .motorVehicleLoans, .option1a => some .score1
  | .motorVehicleLoans, .option1b => some .score1
  | .motorVehicleLoans, .option2a => some .score2
  | .motorVehicleLoans, .option2b => some .score3
  | .motorVehicleLoans, .option3a => some .score4
  | .motorVehicleLoans, .option3b => some .score5
  | .sovereignDebt, .option1a => some .score1
  | .sovereignDebt, .option1b => some .score2
  | .sovereignDebt, .option2a => some .score3
  | .sovereignDebt, .option3a => some .score4
  | .sovereignDebt, .option3b => some .score5
  | _, _ => none

/-- Source says mixed data cannot score better than the lowest-rated option used. -/
def mixedScoreNotBetter (options : List DataQualityScore) (result : DataQualityScore) : Prop :=
  ∀ s ∈ options, s.value ≤ result.value

/-- User-attested conditions, not evidence verification: best available data; supplier-specific
    factors preferred; add process emissions where specified; rationale for alternative
    sector financial indicators; option 2a only applicable to Scope 1 and 2. -/
structure EstimationEvidence where
  bestAvailableDataUsed : Bool
  supplierFactorPreferred : Bool
  processEmissionsIncluded : Bool
  alternativeIndicatorRationaleTransparent : Bool
  option2aScopeLimitedTo1And2 : Bool
  deriving DecidableEq, Repr

def estimationConditions (e : EstimationEvidence) : Prop :=
  e.bestAvailableDataUsed = true ∧ e.supplierFactorPreferred = true ∧
  e.processEmissionsIncluded = true ∧ e.alternativeIndicatorRationaleTransparent = true ∧
  e.option2aScopeLimitedTo1And2 = true

example : scoreFor .listedEquityAndCorporateBonds .option1a = some .score1 := by decide
example : scoreFor .businessLoansAndUnlistedEquity .option2a = some .score3 := by decide
example : scoreFor .businessLoansAndUnlistedEquity .option2b = some .score3 := by decide
example : scoreFor .businessLoansAndUnlistedEquity .option3a = some .score4 := by decide
example : scoreFor .businessLoansAndUnlistedEquity .option3b = some .score5 := by decide
example : scoreFor .projectFinance .option2a = some .score3 := by decide
example : scoreFor .projectFinance .option2b = some .score3 := by decide
example : scoreFor .projectFinance .option3a = some .score4 := by decide
example : scoreFor .projectFinance .option3b = some .score5 := by decide
end GlobalESGLean.Standards.PCAF.DataHierarchy

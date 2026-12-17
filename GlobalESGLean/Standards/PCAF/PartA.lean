import GlobalESGLean.Standards.GHGProtocol.Corporate

/-!
# PCAF Global GHG Accounting and Reporting Standard, Part A (Second Edition, 2022)
Source: official_sources/global/PCAF/PCAF_Global_GHG_Accounting_Standard_PartA_Second_Edition_2022.pdf
SHA256: ca60a5d6b417. Issuer: Partnership for Carbon Accounting Financials (PCAF).
Jurisdiction: global. ESG dimensions: environmental, governance.
Selected chapters 4–6, especially measurement, operational/financial-control
consolidation, proportional attribution, metric reporting, portfolio scope splitting
and 1 (highest)–5 (lowest) data quality score. Application recognizes loans, listed
and unlisted equity, corporate bonds, project finance, CRE, mortgages, motor vehicle
loans and sovereign debt. Integer division deliberately floors scaled attribution;
portfolio weighted score remains an exact rational numerator/denominator pair.
Asset-class-specific denominators and scorecards, seven-gas conversion factors,
assurance and exclusion justification require audit against complete source tables.
-/
namespace GlobalESGLean.Standards.PCAF.PartA

/-- Financial activity classes covered by the 2022 second edition. -/
inductive AssetClass where
  | listedEquity | corporateBond | businessLoan | unlistedEquity | projectFinance
  | commercialRealEstate | mortgage | motorVehicleLoan | sovereignDebt
  deriving DecidableEq, Repr

/-- Nine instrument subclasses named in PCAF's chapter 5 coverage figure; owners
are explicit links to the companion's seven grouped classes. -/
inductive SubClass where
  | listedEquity | corporateBond | businessLoan | unlistedEquity | projectFinance
  | commercialRealEstate | mortgage | motorVehicleLoan | sovereignDebt
  deriving DecidableEq, Repr

/-- Explicit mapping; no text/name matching is used. -/
inductive GroupedAssetClass where
  | listedEquityAndCorporateBonds | businessLoansAndUnlistedEquity | projectFinance
  | commercialRealEstate | mortgages | motorVehicleLoans | sovereignDebt
  deriving DecidableEq, Repr

def subclassOwner : SubClass → GroupedAssetClass
  | .listedEquity | .corporateBond => .listedEquityAndCorporateBonds
  | .businessLoan | .unlistedEquity => .businessLoansAndUnlistedEquity
  | .projectFinance => .projectFinance
  | .commercialRealEstate => .commercialRealEstate
  | .mortgage => .mortgages
  | .motorVehicleLoan => .motorVehicleLoans
  | .sovereignDebt => .sovereignDebt

/-- Every fine-grained source subclass has a defined grouped-class owner. -/
theorem everySubclassHasOwner (s : SubClass) : ∃ a, subclassOwner s = a := by
  exact ⟨subclassOwner s, rfl⟩

/-- PCAF attribution denominator family, selected by the financial asset class. -/
inductive DenominatorKind where
  | evic | outstandingDebtAndEquity | projectCapital | propertyValue | vehicleValue | sovereignDebtOutstanding
  deriving DecidableEq, Repr

def denominatorKind : AssetClass → DenominatorKind
  | .listedEquity | .corporateBond => .evic
  | .businessLoan | .unlistedEquity => .outstandingDebtAndEquity
  | .projectFinance => .projectCapital
  | .commercialRealEstate | .mortgage => .propertyValue
  | .motorVehicleLoan => .vehicleValue
  | .sovereignDebt => .sovereignDebtOutstanding

/-- Denominator lookup distinguishes missing required data from a generic fallback. -/
inductive DenominatorResult where
  | available (value : Nat)
  | missingRequired (kind : DenominatorKind)
  deriving DecidableEq, Repr

def requireDenominator (kind : DenominatorKind) (value : Option Nat) : DenominatorResult :=
  match value with
  | some n => .available n
  | none => .missingRequired kind

/-- Each exposure's outstanding amount and borrower emissions, in scaled integer units. -/
structure Exposure where
  assetClass : AssetClass
  outstanding : Nat
  totalEquityAndDebt : Nat
  borrowerScope1TCO2e : Nat
  borrowerScope2TCO2e : Nat
  borrowerScope3TCO2e : Nat
  dataQualityScore : Nat
  deriving Repr

/-- PCAF score is bounded 1 (best) through 5 (lowest). -/
def ValidScore (e : Exposure) : Prop := 1 ≤ e.dataQualityScore ∧ e.dataQualityScore ≤ 5

/-- Attribution is the exposure divided by total borrower/project equity and debt.
Invalid zero denominator yields none, and the quotient is scaled basis points. -/
def attributionBasisPoints (e : Exposure) : Option Nat :=
  if e.totalEquityAndDebt = 0 then none
  else some (e.outstanding * 10000 / e.totalEquityAndDebt)

-- replaced below
/-- Exact ratio retained until final display. -/
structure EmissionsFraction where
  numerator : Nat
  denominator : Nat
  deriving DecidableEq, Repr

def financed12Exact (e : Exposure) : Option EmissionsFraction :=
  if e.totalEquityAndDebt = 0 then none else some ⟨e.outstanding * (e.borrowerScope1TCO2e + e.borrowerScope2TCO2e), e.totalEquityAndDebt⟩
def financed3Exact (e : Exposure) : Option EmissionsFraction :=
  if e.totalEquityAndDebt = 0 then none else some ⟨e.outstanding * e.borrowerScope3TCO2e, e.totalEquityAndDebt⟩
def displayTonnes (f : EmissionsFraction) : Nat := f.numerator / f.denominator
def financed12 (e : Exposure) : Option Nat := (financed12Exact e).map displayTonnes
def financed3 (e : Exposure) : Option Nat := (financed3Exact e).map displayTonnes


/-- Exposure evidence for category-15 reporting and exclusions. -/
structure PortfolioEvidence where
  controlApproachOperationalOrFinancial : Bool
  absoluteFinancedEmissionsMeasured : Bool
  category15Reported : Bool
  exclusionsDisclosedAndJustified : Bool
  fixedReportingPointAndAnnualAlignment : Bool
  mostRecentAppropriateData : Bool
  deriving Repr

/-- Selected cross-asset-class requirements from PCAF chapter 4. -/
def PortfolioRequirements (p : PortfolioEvidence) : Prop :=
  p.controlApproachOperationalOrFinancial = true ∧
  p.absoluteFinancedEmissionsMeasured = true ∧ p.category15Reported = true ∧
  p.exclusionsDisclosedAndJustified = true ∧
  p.fixedReportingPointAndAnnualAlignment = true ∧ p.mostRecentAppropriateData = true

/-- Weighted quality score calculated exactly, before quotient rounding. -/
structure WeightedScore where
  amountTimesScore : Nat
  totalAmount : Nat
  deriving DecidableEq, Repr

/-- A score average is represented as a rational pair; zero portfolio has no average. -/
def weightedScore (es : List Exposure) : Option WeightedScore :=
  let numerator := es.foldr (fun e n => n + e.outstanding * e.dataQualityScore) 0
  let denominator := es.foldr (fun e n => n + e.outstanding) 0
  if denominator = 0 then none else some ⟨numerator, denominator⟩

/-- Test bounded score inputs across a portfolio. -/
def ScoresValid (es : List Exposure) : Prop := ∀ e ∈ es, ValidScore e

/-- Runtime gate links accepted portfolio averaging to the source score range. -/
def scoreIsValid (e : Exposure) : Bool := 1 ≤ e.dataQualityScore && e.dataQualityScore ≤ 5
def checkedWeightedScore (es : List Exposure) : Option WeightedScore :=
  if es.all scoreIsValid then weightedScore es else none

/-- Combined score numerator lies between 1 and 5 times total amount. -/
theorem checkedNumeratorBounds (es : List Exposure) (h : ScoresValid es) :
    (es.foldr (fun e n => n + e.outstanding * e.dataQualityScore) 0) ≥
      (es.foldr (fun e n => n + e.outstanding) 0) ∧
    (es.foldr (fun e n => n + e.outstanding * e.dataQualityScore) 0) ≤
      5 * (es.foldr (fun e n => n + e.outstanding) 0) := by
  induction es with
  | nil => simp
  | cons e es ih =>
    have he := h e (by simp)
    have ht : ScoresValid es := by
      intro x hx
      exact h x (by simp [hx])
    have tail := ih ht
    have low := Nat.mul_le_mul_left e.outstanding he.1
    have high := Nat.mul_le_mul_left e.outstanding he.2
    simp at low high
    simp only [List.foldr_cons]
    constructor
    · omega
    · omega

/-- If an accepted weighted score exists, its stored numerator has the combined 1×–5× bound. -/
theorem checkedWeightedScore_numerator_bounds (es : List Exposure)
    (h : ScoresValid es) (hs : checkedWeightedScore es = some w) :
    w.totalAmount ≤ w.amountTimesScore ∧ w.amountTimesScore ≤ 5 * w.totalAmount := by
  have bounds := checkedNumeratorBounds es h
  simp [checkedWeightedScore, scoreIsValid] at hs
  rcases hs with ⟨_, hs⟩
  simp only [weightedScore] at hs
  split at hs
  · simp at hs
  · injection hs with hw
    subst w
    exact bounds


/-- Illustrative business loan: 20% attribution of a borrower emitting 100 tonnes S1+2. -/
def sample : Exposure := ⟨.businessLoan, 200, 1000, 60, 40, 500, 2⟩

/-- Illustrative category-15 arithmetic; this is not an audited portfolio. -/
def sampleCheck : Bool := attributionBasisPoints sample == some 2000 &&
  financed12 sample == some 20 && financed3 sample == some 100

example : (subclassOwner .listedEquity) = .listedEquityAndCorporateBonds := by decide
example : requireDenominator .evic none = .missingRequired .evic := by decide

/-- Two-stage integer truncation loses a unit for 1/3 × 3; exact fraction retains 1. -/
def thirdsExample : Exposure := ⟨.businessLoan, 1, 3, 1, 2, 0, 2⟩
example : attributionBasisPoints thirdsExample = some 3333 := by decide
example : financed12 thirdsExample = some 1 := by decide
example : ((attributionBasisPoints thirdsExample).getD 0 * 3) / 10000 = 0 := by decide

example : weightedScore [sample] = some ⟨400, 200⟩ := by decide
example : (400 : Nat) ≥ 200 ∧ 400 ≤ 5 * 200 := by decide
example : checkedWeightedScore [sample] = some ⟨400, 200⟩ := by decide


theorem zero_denominator (e : Exposure) (h : e.totalEquityAndDebt = 0) :
    attributionBasisPoints e = none := by simp [attributionBasisPoints, h]

end GlobalESGLean.Standards.PCAF.PartA

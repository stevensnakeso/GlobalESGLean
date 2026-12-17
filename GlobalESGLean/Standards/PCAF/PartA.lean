import GlobalESGLean.Shared.TextEvidence
import GlobalESGLean.Standards.GHGProtocol.Corporate
import GlobalESGLean.Standards.PCAF.AssetClasses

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
Asset-class-specific denominator source table, bounded units, and data availability requirements are modeled below. PCAF Second Edition (2022), printed p. 116 (sovereign debt attribution): outstanding sovereign debt amount divided by PPP-adjusted GDP; PDF text extraction confirms “PPP-adjusted Gross Domestic Product (GDP)” in the sovereign methodology table. GDP is a country-level monetary amount aligned to the reporting valuation point; absent values must be treated as missing, never replaced by another class denominator. Other denominators are enterprise value including cash (EVIC), borrower total equity and debt, project total capital, property value, and vehicle value, respectively; amounts share the exposure-currency/reporting valuation basis. The bounded model does not prescribe a specific external data provider or imputation.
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

def subclassOwner : SubClass → GlobalESGLean.Standards.PCAF.AssetClasses.AssetClass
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
  | evic | outstandingDebtAndEquity | projectCapital | propertyValue | vehicleValue | pppAdjustedGDP
  deriving DecidableEq, Repr

def denominatorKind : AssetClass → DenominatorKind
  | .listedEquity | .corporateBond => .evic
  | .businessLoan | .unlistedEquity => .outstandingDebtAndEquity
  | .projectFinance => .projectCapital
  | .commercialRealEstate | .mortgage => .propertyValue
  | .motorVehicleLoan => .vehicleValue
  | .sovereignDebt => .pppAdjustedGDP

/-- Denominator lookup distinguishes missing required data from a generic fallback. -/
inductive DenominatorResult where
  | available (value : Nat)
  | missingRequired (kind : DenominatorKind)
  | zeroRequired (kind : DenominatorKind)
  | mismatchedKind (expected supplied : DenominatorKind)
  deriving DecidableEq, Repr

def requireDenominator (kind : DenominatorKind) (value : Option Nat) : DenominatorResult :=
  match value with
  | some 0 => .zeroRequired kind
  | some n => .available n
  | none => .missingRequired kind

/-- Select and validate the denominator once; wrong-family inputs are rejected. -/
def selectDenominator (asset : AssetClass) (suppliedKind : DenominatorKind)
    (value : Option Nat) : DenominatorResult :=
  let expected := denominatorKind asset
  if expected != suppliedKind then .mismatchedKind expected suppliedKind
  else requireDenominator expected value

def denominatorValue : DenominatorResult → Option Nat
  | .available n => some n
  | _ => none

/-- Per-class denominator audit metadata. Values use monetary amounts in exposure currency
at the reporting valuation point; missing source data is reported as missing (never zero-imputed).
PCAF Second Edition (2022), Chapter 5: listed equity/corporate bonds EVIC (company-level); business
loans/unlisted equity borrower total equity+debt; project finance total project capital; CRE and
mortgages property value; vehicle loans vehicle value; sovereign debt outstanding sovereign debt /
PPP-adjusted GDP (printed p.116). The standard does not prescribe universal provider or fallback. -/
structure DenominatorMetadata where
  kind : DenominatorKind
  source : String
  unit : String
  valuationTime : String
  missingHandling : String
  deriving DecidableEq, Repr

def denominatorMetadata : DenominatorKind → DenominatorMetadata
  | .evic => ⟨.evic, "EVIC, company statements; PCAF 2nd ed. (2022), Chapter 5.1, p.49 onward", "exposure currency", "reporting valuation point", "missingRequired; no proxy substituted"⟩
  | .outstandingDebtAndEquity => ⟨.outstandingDebtAndEquity, "borrower total equity and debt; PCAF 2nd ed. (2022), §5.2, p.66 onward", "exposure currency", "reporting valuation point", "missingRequired; no proxy substituted"⟩
  | .projectCapital => ⟨.projectCapital, "total project capital; PCAF 2nd ed. (2022), §5.3, p.79 onward", "project currency", "reporting valuation point", "missingRequired; no proxy substituted"⟩
  | .propertyValue => ⟨.propertyValue, "property value; PCAF 2nd ed. (2022), §§5.4–5.5, pp.88,94 onward", "property/exposure currency", "loan reporting valuation point", "missingRequired; no property value means no attribution"⟩
  | .vehicleValue => ⟨.vehicleValue, "vehicle value; PCAF 2nd ed. (2022), §5.6, p.101 onward", "vehicle/exposure currency", "loan reporting valuation point", "missingRequired; no proxy substituted"⟩
  | .pppAdjustedGDP => ⟨.pppAdjustedGDP, "PPP-adjusted GDP; PCAF Part A 2nd ed. (2022), §5.7, printed p.116 (method begins p.109)", "PPP-adjusted GDP currency units", "country GDP aligned to reporting year/valuation point", "missingRequired; no ordinary GDP fallback asserted"⟩


/-- Each exposure's outstanding amount and borrower emissions, in scaled integer units. -/
structure Exposure where
  assetClass : AssetClass
  outstanding : Nat
  amountUnit : String
  amountValuationDate : String
  classDenominator : Option Nat
  suppliedDenominatorKind : DenominatorKind
  denominatorSource : String
  denominatorValuationDate : String
  denominatorUnit : String
  borrowerScope1TCO2e : Nat
  borrowerScope2TCO2e : Nat
  borrowerScope3TCO2e : Nat
  dataQualityScore : Nat
  deriving Repr

/-- Validate ISO calendar dates (YYYY-MM-DD), including month/day bounds and leap years. -/
def validDate (s : String) : Bool :=
  let cs := s.toList
  if cs.length != 10 || cs[4]! != '-' || cs[7]! != '-' then false
  else
    let digits := cs.take 4 ++ (cs.drop 5).take 2 ++ cs.drop 8
    if !digits.all Char.isDigit then false
    else
      let y := (((cs[0]!.toNat - 48) * 1000 + (cs[1]!.toNat - 48) * 100 + (cs[2]!.toNat - 48) * 10 + (cs[3]!.toNat - 48)))
      let m := (cs[5]!.toNat - 48) * 10 + (cs[6]!.toNat - 48)
      let d := (cs[8]!.toNat - 48) * 10 + (cs[9]!.toNat - 48)
      let leap := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)
      let maxDay := if m == 2 then (if leap then 29 else 28) else if [4, 6, 9, 11].contains m then 30 else 31
      y > 0 && m >= 1 && m <= 12 && d >= 1 && d <= maxDay

inductive EvidenceIssue where
  | invalidAmountUnit | invalidDenominatorUnit | invalidAmountDate | invalidDenominatorDate
  | mismatchedValuationDate | missingSource | invalidDenominator
  deriving DecidableEq, Repr

/-- Evidence units are normalized labels, not ISO currency codes. Project capital
must be converted to the exposure-currency basis; property and vehicle own-currency
amounts are accepted as declared evidence labels (conversion must be done upstream).
Sovereign GDP uses PPP-adjusted units. Denominator labels are class-bound. -/
def allowedDenominatorUnit : DenominatorKind → String → Bool
  | .pppAdjustedGDP, u => u == "PPP-adjusted GDP currency units"
  | .projectCapital, u => u == "exposure currency" || u == "project currency"
  | .propertyValue, u => u == "exposure currency" || u == "property currency"
  | .vehicleValue, u => u == "exposure currency" || u == "vehicle currency"
  | .evic, u => u == "exposure currency"
  | .outstandingDebtAndEquity, u => u == "exposure currency"

def textHasContent (s : String) : Bool := GlobalESGLean.Shared.hasEvidenceContent s

/-- Common evidence gate used by the default and explicit-denominator reporting APIs. -/
def evidenceIssues (e : Exposure) (kind : DenominatorKind) (value : Option Nat) : List EvidenceIssue :=
  let amountUnitOk := e.amountUnit == "exposure currency"
  let denomUnitOk := allowedDenominatorUnit kind e.denominatorUnit
  let amountDateOk := validDate e.amountValuationDate
  let denomDateOk := validDate e.denominatorValuationDate
  (if amountUnitOk then [] else [.invalidAmountUnit]) ++
  (if denomUnitOk then [] else [.invalidDenominatorUnit]) ++
  (if amountDateOk then [] else [.invalidAmountDate]) ++
  (if denomDateOk then [] else [.invalidDenominatorDate]) ++
  (if e.amountValuationDate == e.denominatorValuationDate then [] else [.mismatchedValuationDate]) ++
  (if textHasContent e.denominatorSource then [] else [.missingSource]) ++
  (if denominatorValue (selectDenominator e.assetClass kind value) |>.isSome then [] else [.invalidDenominator])

def verifiedDenominator (e : Exposure) (kind : DenominatorKind) (value : Option Nat) : Except (List EvidenceIssue) Nat :=
  if kind != e.suppliedDenominatorKind || value != e.classDenominator then .error [.invalidDenominator] else
  match evidenceIssues e kind value with
  | [] => match denominatorValue (selectDenominator e.assetClass kind value) with
    | some n => .ok n
    | none => .error [.invalidDenominator]
  | issues => .error issues

/-- Executable Boolean view of evidence validity; suitable for `decide` regressions. -/
def verifiedDenominatorBool (e : Exposure) (kind : DenominatorKind) (value : Option Nat) : Bool :=
  match verifiedDenominator e kind value with
  | .ok _ => true
  | .error _ => false

/-- PCAF score is bounded 1 (best) through 5 (lowest). -/
def ValidScore (e : Exposure) : Prop := 1 ≤ e.dataQualityScore ∧ e.dataQualityScore ≤ 5

/-- Attribution is the exposure divided by total borrower/project equity and debt.
Invalid zero denominator yields none, and the quotient is scaled basis points. -/
def attributionBasisPoints (e : Exposure) : Option Nat :=
  match denominatorValue (selectDenominator e.assetClass e.suppliedDenominatorKind e.classDenominator) with
  | none => none
  | some d => some (e.outstanding * 10000 / d)

-- replaced below
/-- Exact ratio retained until final display. -/
structure EmissionsFraction where
  numerator : Nat
  denominator : Nat
  deriving DecidableEq, Repr

def financed12Exact (e : Exposure) : Option EmissionsFraction :=
  match denominatorValue (selectDenominator e.assetClass e.suppliedDenominatorKind e.classDenominator) with
  | none => none
  | some d => some ⟨e.outstanding * (e.borrowerScope1TCO2e + e.borrowerScope2TCO2e), d⟩
def financed3Exact (e : Exposure) : Option EmissionsFraction :=
  match denominatorValue (selectDenominator e.assetClass e.suppliedDenominatorKind e.classDenominator) with
  | none => none
  | some d => some ⟨e.outstanding * e.borrowerScope3TCO2e, d⟩
def displayTonnes (f : EmissionsFraction) : Option Nat :=
  if f.denominator = 0 then none else some (f.numerator / f.denominator)

def attributionWithDenominator (e : Exposure) (kind : DenominatorKind)
    (denominator : Option Nat) : Option Nat :=
  match denominatorValue (selectDenominator e.assetClass kind denominator) with
  | none => none
  | some d => some (e.outstanding * 10000 / d)

/-- Exact financed emissions use the same class-specific denominator selector. -/
def financedExactWithDenominator (e : Exposure) (kind : DenominatorKind)
    (denominator : Option Nat) (scope3 : Bool) : Option EmissionsFraction :=
  match denominatorValue (selectDenominator e.assetClass kind denominator) with
  | none => none
  | some d =>
      let emissions := if scope3 then e.borrowerScope3TCO2e else e.borrowerScope1TCO2e + e.borrowerScope2TCO2e
      some ⟨e.outstanding * emissions, d⟩

/-- Denominator-family-aware exact Scope 1+2 financed emissions. -/
def financed12WithDenominator (e : Exposure) (kind : DenominatorKind)
    (denominator : Option Nat) : Option EmissionsFraction :=
  financedExactWithDenominator e kind denominator false

/-- Denominator-family-aware exact Scope 3 financed emissions. -/
def financed3WithDenominator (e : Exposure) (kind : DenominatorKind)
    (denominator : Option Nat) : Option EmissionsFraction :=
  financedExactWithDenominator e kind denominator true

/-- Mortgage without a property value is missing data, not a fabricated 1000-unit denominator. -/
def missingMortgagePropertyValue : DenominatorResult :=
  selectDenominator .mortgage .propertyValue none

example : missingMortgagePropertyValue = .missingRequired .propertyValue := by decide
example : selectDenominator .mortgage .propertyValue (some 0) = .zeroRequired .propertyValue := by decide
example : selectDenominator .mortgage .evic (some 1000) = .mismatchedKind .propertyValue .evic := by decide

def financed12 (e : Exposure) : Option Nat := ((financed12Exact e).map displayTonnes).join

def financed3 (e : Exposure) : Option Nat := ((financed3Exact e).map displayTonnes).join

/-- Reportable outputs are separate from pure arithmetic: all evidence must pass. -/
def verifiedFinanced12WithDenominator (e : Exposure) (kind : DenominatorKind)
    (denominator : Option Nat) : Except (List EvidenceIssue) Nat := do
  if denominator != e.classDenominator then .error [.invalidDenominator] else pure ()
  let d ← verifiedDenominator e kind denominator
  match financedExactWithDenominator e kind (some d) false with
  | none => .error [.invalidDenominator]
  | some f => match displayTonnes f with
    | none => .error [.invalidDenominator]
    | some n => .ok n

def verifiedFinanced12 (e : Exposure) : Except (List EvidenceIssue) Nat :=
  verifiedFinanced12WithDenominator e e.suppliedDenominatorKind e.classDenominator

def verifiedFinanced3WithDenominator (e : Exposure) (kind : DenominatorKind)
    (denominator : Option Nat) : Except (List EvidenceIssue) Nat := do
  if denominator != e.classDenominator then .error [.invalidDenominator] else pure ()
  let d ← verifiedDenominator e kind denominator
  match financedExactWithDenominator e kind (some d) true with
  | none => .error [.invalidDenominator]
  | some f => match displayTonnes f with
    | none => .error [.invalidDenominator]
    | some n => .ok n

def verifiedFinanced3 (e : Exposure) : Except (List EvidenceIssue) Nat :=
  verifiedFinanced3WithDenominator e e.suppliedDenominatorKind e.classDenominator

/-- A replacement denominator and all of its provenance travel as one evidence input.
The caller must supply a traceable record identifier; the value is never paired with old metadata. -/
structure DenominatorEvidence where
  value : Nat
  kind : DenominatorKind
  evidenceId : String
  valuationDate : String
  unit : String
  source : String
  deriving DecidableEq, Repr

def withDenominatorEvidence (e : Exposure) (d : DenominatorEvidence) : Exposure :=
  { assetClass := e.assetClass, outstanding := e.outstanding, amountUnit := e.amountUnit,
    amountValuationDate := e.amountValuationDate, classDenominator := some (d.value),
    suppliedDenominatorKind := d.kind, denominatorSource := d.source,
    denominatorValuationDate := d.valuationDate, denominatorUnit := d.unit,
    borrowerScope1TCO2e := e.borrowerScope1TCO2e, borrowerScope2TCO2e := e.borrowerScope2TCO2e,
    borrowerScope3TCO2e := e.borrowerScope3TCO2e, dataQualityScore := e.dataQualityScore }

def verifiedReplacementFinanced12 (e : Exposure) (d : DenominatorEvidence) : Except (List EvidenceIssue) Nat :=
  if !textHasContent d.evidenceId then .error [.missingSource]
  else verifiedFinanced12WithDenominator (withDenominatorEvidence e d) d.kind (some d.value)

def verifiedReplacementFinanced3 (e : Exposure) (d : DenominatorEvidence) : Except (List EvidenceIssue) Nat :=
  if !textHasContent d.evidenceId then .error [.missingSource]
  else verifiedFinanced3WithDenominator (withDenominatorEvidence e d) d.kind (some d.value)

/-- Boolean public-result views for decidable regression checks. -/
def verifiedFinanced12Bool (e : Exposure) : Bool :=
  match verifiedFinanced12 e with | .ok _ => true | .error _ => false

def verifiedFinanced3Bool (e : Exposure) : Bool :=
  match verifiedFinanced3 e with | .ok _ => true | .error _ => false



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
def sample : Exposure := ⟨.businessLoan, 200, "exposure currency", "2026-12-31", some 1000, .outstandingDebtAndEquity, "borrower balance sheet", "2026-12-31", "exposure currency", 60, 40, 500, 2⟩

/-- Illustrative category-15 arithmetic; this is not an audited portfolio. -/
example : displayTonnes ⟨42, 0⟩ = none := by decide
example : displayTonnes ⟨0, 7⟩ = some 0 := by decide


example : (subclassOwner .listedEquity) = .listedEquityAndCorporateBonds := by decide
example : requireDenominator .evic none = .missingRequired .evic := by decide

def mortgageWithUnlabelledOldDebt : Exposure := ⟨.mortgage, 200, "exposure currency", "2026-12-31", some 1000, .outstandingDebtAndEquity, "borrower balance sheet", "2026-12-31", "property currency", 60, 40, 500, 2⟩
example : attributionBasisPoints mortgageWithUnlabelledOldDebt = none := by decide
def mortgageWithPropertyValue : Exposure := ⟨.mortgage, 200, "exposure currency", "2026-12-31", some 1000, .propertyValue, "property appraisal", "2026-12-31", "property currency", 60, 40, 500, 2⟩
example : attributionBasisPoints mortgageWithPropertyValue = some 2000 := by decide

/-- Corporate loan changed to a mortgage but lacking its property value cannot silently
reuse the borrower balance sheet or display the former `some 20` result. -/
def mortgageWithoutPropertyValue : Exposure := ⟨.mortgage, 200, "exposure currency", "2026-12-31", none, .propertyValue, "property appraisal", "2026-12-31", "property currency", 60, 40, 500, 2⟩
example : attributionBasisPoints mortgageWithoutPropertyValue = none := by decide
example : financed12 mortgageWithoutPropertyValue = none := by decide
example : financed3 mortgageWithoutPropertyValue = none := by decide

/-- Nine source subclasses mapped to valid denominators and checked for missing-input rejection. -/
def subclassDenominatorCases : List (AssetClass × DenominatorKind) := [
  (.listedEquity, .evic), (.corporateBond, .evic),
  (.businessLoan, .outstandingDebtAndEquity), (.unlistedEquity, .outstandingDebtAndEquity),
  (.projectFinance, .projectCapital), (.commercialRealEstate, .propertyValue),
  (.mortgage, .propertyValue), (.motorVehicleLoan, .vehicleValue),
  (.sovereignDebt, .pppAdjustedGDP)]
example : subclassDenominatorCases.length = 9 := by decide
example : subclassDenominatorCases.all (fun p =>
    selectDenominator p.1 p.2 (some 0) == .zeroRequired p.2) = true := by decide
example : subclassDenominatorCases.all (fun p =>
    selectDenominator p.1 .evic (some 500) ==
      (if p.2 == .evic then .available 500 else .mismatchedKind p.2 .evic)) = true := by decide
example : subclassDenominatorCases.all (fun p =>
    selectDenominator p.1 p.2 (some 500) == .available 500) = true := by decide
example : subclassDenominatorCases.all (fun p =>
    selectDenominator p.1 p.2 none == .missingRequired p.2) = true := by decide

/-- Two-stage integer truncation loses a unit for 1/3 × 3; exact fraction retains 1. -/
def thirdsExample : Exposure := ⟨.businessLoan, 1, "exposure currency", "2026-12-31", some 3, .outstandingDebtAndEquity, "borrower balance sheet", "2026-12-31", "exposure currency", 1, 2, 0, 2⟩
example : attributionBasisPoints thirdsExample = some 3333 := by decide
example : financed12 thirdsExample = some 1 := by decide
example : ((attributionBasisPoints thirdsExample).getD 0 * 3) / 10000 = 0 := by decide

example : weightedScore [sample] = some ⟨400, 200⟩ := by decide
example : (400 : Nat) ≥ 200 ∧ 400 ≤ 5 * 200 := by decide
example : checkedWeightedScore [sample] = some ⟨400, 200⟩ := by decide


theorem missing_denominator (e : Exposure) (h : e.classDenominator = none) :
    attributionBasisPoints e = none := by
  cases hd : e.classDenominator with
  | none =>
      by_cases hk : denominatorKind e.assetClass = e.suppliedDenominatorKind <;>
        simp [attributionBasisPoints, selectDenominator, denominatorValue, requireDenominator, hd, hk]
  | some n => simp_all


example : textHasContent "\u00a0" = false := by decide
example : textHasContent "\u3000" = false := by decide
example : textHasContent "\t" = false := by decide
example : textHasContent "evidence" = true := by decide
example : verifiedFinanced12Bool { sample with denominatorSource := "\u00a0" } = false := by decide
example : verifiedFinanced3Bool { sample with denominatorSource := " " } = false := by decide
example : verifiedDenominatorBool sample .outstandingDebtAndEquity (some 1) = false := by decide
example : (verifiedReplacementFinanced12 sample
    ⟨1, .outstandingDebtAndEquity, "record-2", "2026-12-31", "exposure currency", "updated borrower statement"⟩).isOk = true := by decide
example : (verifiedReplacementFinanced12 sample
    ⟨1, .outstandingDebtAndEquity, "  ", "2026-12-31", "exposure currency", "updated borrower statement"⟩).isOk = false := by decide

end GlobalESGLean.Standards.PCAF.PartA

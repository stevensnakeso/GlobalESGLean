import GlobalESGLean.Standards.GHGProtocol.Scope3Categories

/-!
# Bounded Scope 3 category equations and boundary screens

Based on GHG Protocol Scope 3 Standard (2011), Table 5.4 and §§5.5, 6–9.
All arithmetic uses nonnegative integers; multiplication is divided by a positive
scale and floored once. Values are illustrative normalized activity/factor units,
not asserted physical units. Bool fields are documentary attestations, not proof.
-/
namespace GlobalESGLean.Standards.GHGProtocol.Scope3Equations

open GlobalESGLean.Standards.GHGProtocol.Scope3
open GlobalESGLean.Standards.GHGProtocol.Scope3Categories

/-- Coverage labels distinguish executable equations from estimates and attestations. -/
inductive CoverageStatus where
  | actualFormula | estimate | humanConfirmed | uncovered
  deriving DecidableEq, Repr, BEq

/-- A row cross-references category methods, equation availability, and inventory indexing. -/
structure CoverageCrossReference where
  category : Category
  methodModelled : Bool
  equationModelled : Bool
  inventoryIndexed : Bool
  status : CoverageStatus
  deriving DecidableEq, Repr

/-- All fifteen categories have inventory slots. Current equations are normalized screens;
therefore formula-bearing rows are estimates, not issuer-verified actuals. Category 8 has a
normalized leased-period formula, but its human-confirmation requirement concerns establishing
lessee applicability, lease period, and Scope 1/2 overlap; calculation method and evidence state
are separate dimensions. Categories 13/14 currently have human-confirmation boundaries only. -/
def coverageCrossReference : List CoverageCrossReference := [
  ⟨.purchasedGoodsServices, true, true, true, .estimate⟩,
  ⟨.capitalGoods, true, true, true, .estimate⟩,
  ⟨.fuelEnergyRelated, true, true, true, .estimate⟩,
  ⟨.upstreamTransport, true, true, true, .estimate⟩,
  ⟨.waste, true, true, true, .estimate⟩,
  ⟨.businessTravel, true, true, true, .estimate⟩,
  ⟨.employeeCommuting, true, true, true, .estimate⟩,
  ⟨.upstreamLeasedAssets, true, true, true, .estimate⟩,
  ⟨.downstreamTransport, true, true, true, .estimate⟩,
  ⟨.processingSoldProducts, true, true, true, .estimate⟩,
  ⟨.useSoldProducts, true, true, true, .estimate⟩,
  ⟨.endOfLife, true, true, true, .estimate⟩,
  ⟨.downstreamLeasedAssets, true, false, true, .humanConfirmed⟩,
  ⟨.franchises, true, false, true, .humanConfirmed⟩,
  ⟨.investments, true, true, true, .estimate⟩]
example : coverageCrossReference.length = 15 := by decide
example : (coverageCrossReference.filter fun r => r.status == .uncovered).length = 0 := by decide
example : (coverageCrossReference.filter fun r => r.status == .humanConfirmed).length = 2 := by decide
example : (coverageCrossReference.map (·.category)) == GlobalESGLean.Standards.GHGProtocol.Scope3.allCategories := by decide
example : (coverageCrossReference.map (·.category)).Nodup := by decide

/-- Generic activity × factor emissions, flooring after multiplication. -/
def emissions (activity factor scale : Nat) : Option Nat :=
  if scale = 0 then none else some (activity * factor / scale)

/-- Aggregate only when every component computed; invalid category inputs propagate as `none`. -/
def aggregateEmissions : List (Option Nat) → Option Nat
  | [] => some 0
  | none :: _ => none
  | some x :: xs => (aggregateEmissions xs).map (x + ·)



/-- Category 1: cradle-to-gate purchased product/service quantity × product factor.
Hierarchy: supplier-specific; hybrid supplier-specific; average-data; spend-based.
Exclude categories 2–8 and emissions from sources owned/controlled by reporter. -/
def cat1 (quantity cradleToGateFactor scale : Nat) : Option Nat := emissions quantity cradleToGateFactor scale
/-- Reporter attests acquired in reporting year, cradle-to-gate through receipt,
other upstream categories and own scope 1/2 were screened, and factor/data quality evidenced. -/
def cat1Boundary (acquiredThisYear cradleToGate excludesCat2to8 excludesOwnSources evidence : Bool) : Bool :=
  acquiredThisYear && cradleToGate && excludesCat2to8 && excludesOwnSources && evidence

/-- Category 3: purchased fuel/energy consumption × applicable upstream factor.
Separate upstream fuel, generation-fuel, and transmission/distribution components
as applicable; exclude combustion/use already in scopes 1 and 2. -/
def cat3 (consumption upstreamFactor scale : Nat) : Option Nat := emissions consumption upstreamFactor scale
/-- Attestation that applicable activity (fuel/electricity/steam/heating/cooling)
and upstream components are counted, while scope 1/2 combustion is excluded. -/
def cat3Boundary (purchasedAndConsumed applicableActivity upstreamOnly excludesScope12 evidence : Bool) : Bool :=
  purchasedAndConsumed && applicableActivity && upstreamOnly && excludesScope12 && evidence

/-- Category 4: tonne-distance or service activity × transport/storage factor.
Methods include distance-based, activity-based and spend-based. Products purchased
in reporting year and third-party purchased transport services are in scope. -/
def cat4 (transportActivity transportFactor scale : Nat) : Option Nat := emissions transportActivity transportFactor scale
/-- Exclude fuel/energy products and upstream supplier-to-tier-1 movements (category 1);
exclude reporter-owned/operated vehicles/facilities. -/
def cat4Boundary (purchasedProductsOrService reportingYear thirdParty excludesFuelEnergy excludesUpstreamOfTier1 evidence : Bool) : Bool :=
  purchasedProductsOrService && reportingYear && thirdParty && excludesFuelEnergy && excludesUpstreamOfTier1 && evidence

/-- Category 5: waste mass by type/treatment × treatment-specific factor.
Waste-type/treatment, activity, and spend methods are source-described families. -/
def cat5 (wasteMass treatmentFactor scale : Nat) : Option Nat := emissions wasteMass treatmentFactor scale
/-- Third-party treatment of waste generated in owned/controlled operations in year;
exclude reporter-owned/operated treatment (scope 1/2); transport is optional. -/
def cat5Boundary (generatedInYear ownOrControlledOperation thirdPartyTreatment excludesOwnTreatment evidence : Bool) : Bool :=
  generatedInYear && ownOrControlledOperation && thirdPartyTreatment && excludesOwnTreatment && evidence

/-- Category 8: leased-asset operational emissions × leased-period fraction.
The fraction denominator is caller-selected units (e.g. days in year); integer
flooring is intentional. Exclude amounts already reported in scopes 1/2. -/
def cat8 (assetOperationalEmissions leasedPeriod periodScale : Nat) : Option Nat := emissions assetOperationalEmissions leasedPeriod periodScale
/-- Lessee-only applicability; account only leased portion of reporting year and
screen for scope 1/2 overlap based on consolidation approach. -/
def cat8Boundary (isLessee operatedThisYear leasedPeriodPositive excludesScope12 evidence : Bool) : Bool :=
  isLessee && operatedThisYear && leasedPeriodPositive && excludesScope12 && evidence

/-- Category 11: units sold × lifetime direct-use emissions per unit.
Direct use is minimum; include significant indirect use; lifetime is expected total
for relevant products sold in reporting year. -/
def cat11 (unitsSold lifetimeUsePerUnit scale : Nat) : Option Nat := emissions unitsSold lifetimeUsePerUnit scale
/-- Attests reporting-year sales, expected full lifetime, direct-use minimum,
assessment of significant indirect use, and evidence/assumptions. -/
def cat11Boundary (soldThisYear lifetime directUse significantIndirectAssessed evidence : Bool) : Bool :=
  soldThisYear && lifetime && directUse && significantIndirectAssessed && evidence

/-- Category 12: units sold × expected end-of-life treatment emissions per unit;
factors/scenarios represent treatment routes and product composition. -/
def cat12 (unitsSold endOfLifePerUnit scale : Nat) : Option Nat := emissions unitsSold endOfLifePerUnit scale
/-- Expected end-of-life for all products sold in reporting year; waste-treatment
company scope 1/2 emissions included, and treatment scenario/evidence documented. -/
def cat12Boundary (soldThisYear expectedEndOfLife includesTreatmentEvidence : Bool) : Bool :=
  soldThisYear && expectedEndOfLife && includesTreatmentEvidence

/-- Category 15: investee scope 1+2 emissions × reporter proportional share.
Portfolio uses fixed-date or representative annual-average holdings; excludes scope 1/2 overlap. -/
def cat15 (investeeScope12 shareBasisPoints : Nat) : Option Nat :=
  if shareBasisPoints ≤ 10000 then emissions investeeScope12 shareBasisPoints 10000 else none

example : cat15 100 20000 = none := by decide
example : cat15 100 0 = some 0 := by decide
example : cat15 100 10000 = some 100 := by decide
example : cat15 100 10001 = none := by decide
/-- Attests profit-motivated investor/financial-service applicability, proportional
allocation, portfolio snapshot/representative average, and scope 1/2 screening. -/
def cat15Boundary (applicable proportionalAllocation portfolioBasis excludesScope12 evidence : Bool) : Bool :=
  applicable && proportionalAllocation && portfolioBasis && excludesScope12 && evidence

/-- Category 2: purchased/acquired capital goods in the reporting year multiplied by
cradle-to-gate factor. The standard's minimum boundary is production of acquired
capital goods; source-described methods include supplier-specific, hybrid, average-data,
and spend-based. Units and factor compatibility remain an external audit. -/
def cat2 (capitalGoodsAcquired cradleToGateFactor scale : Nat) : Option Nat :=
  emissions capitalGoodsAcquired cradleToGateFactor scale
/-- Attests acquisition during reporting year, cradle-to-gate boundary, separation
from category 1, and exclusion of reporter-owned/controlled Scope 1/2 emissions. -/
def cat2Boundary (acquiredThisYear cradleToGate distinctFromCat1 excludesOwnScope12 evidence : Bool) : Bool :=
  acquiredThisYear && cradleToGate && distinctFromCat1 && excludesOwnScope12 && evidence

/-- Category 6: business-trip passenger-distance or trip activity × mode-specific
emission factor. Mode, class, and supplier/activity data choices are not prescribed
by this normalized equation; carrier life-cycle emissions are optional, not minimum. -/
def cat6 (businessTravelActivity modeFactor scale : Nat) : Option Nat :=
  emissions businessTravelActivity modeFactor scale
/-- Attests business-related employee travel in the reporting year, excludes owned
or operated vehicles (Scope 1/2), and documents transport-carrier operational emissions;
vehicle/infrastructure manufacture is optional. -/
def cat6Boundary (businessTripThisYear nonOwnedOrOperated carrierScope12Included evidence : Bool) : Bool :=
  businessTripThisYear && nonOwnedOrOperated && carrierScope12Included && evidence

/-- Category 7: employee commute distance or commute activity × mode-specific factor.
Teleworking is an optional boundary element in the standard, not an asserted minimum. -/
def cat7 (commutingActivity modeFactor scale : Nat) : Option Nat :=
  emissions commutingActivity modeFactor scale
/-- Attests home-to-worksite employee transportation in the reporting year and
Scope 1/2 emissions from employees and transport providers; teleworking is optional. -/
def cat7Boundary (homeToWorkThisYear employeeAndProviderScope12 evidence : Bool) : Bool :=
  homeToWorkThisYear && employeeAndProviderScope12 && evidence

/-- Category 9: downstream distribution activity (e.g. tonne-distance) × mode/storage
factor for sold products. Methods may use distance-, activity-, or spend-based data. -/
def cat9 (downstreamDistributionActivity factor scale : Nat) : Option Nat :=
  emissions downstreamDistributionActivity factor scale
/-- Attests reporting-year sold products transported between reporter operations and
end consumer when not paid for by reporter, including retail/storage, and provider,
distributor, retailer Scope 1/2 use emissions; life-cycle manufacture is optional. -/
def cat9Boundary (soldThisYear afterOperationsNotPaidByReporter retailStorageIncluded providerScope12Included evidence : Bool) : Bool :=
  soldThisYear && afterOperationsNotPaidByReporter && retailStorageIncluded && providerScope12Included && evidence

/-- Category 10: intermediate products sold this reporting year × downstream processing
factor. The standard specifies the downstream processors' Scope 1/2 processing emissions
as minimum; activity/factor unit construction is a normalized screening equation. -/
def cat10 (intermediateProductsSold processingFactor scale : Nat) : Option Nat :=
  emissions intermediateProductsSold processingFactor scale
/-- Attests intermediate products sold in reporting year and downstream-company
Scope 1/2 emissions arising during processing; documents data, allocation, and assumptions. -/
def cat10Boundary (intermediateSoldThisYear downstreamProcessingScope12 evidence : Bool) : Bool :=
  intermediateSoldThisYear && downstreamProcessingScope12 && evidence

/-- Category 13: attestational screening only. The standard defines emissions from
operation of reporter-owned assets leased to other entities (lessor), excluding amounts
in Scope 1/2; it does not provide a universal arithmetic activity/factor formula here. -/
def cat13Boundary (ownedAndLeasedThisYear lessorScope12OfLesseeUse excludesOwnScope12 evidence : Bool) : Bool :=
  ownedAndLeasedThisYear && lessorScope12OfLesseeUse && excludesOwnScope12 && evidence

/-- Category 14: attestational screening only. The standard's minimum is franchisee
Scope 1/2 emissions from operation of franchises in the reporting year not included
in reporter Scope 1/2; no universal arithmetic formula is specified here. -/
def cat14Boundary (franchiseOperatedThisYear franchiseeScope12 excludesReporterScope12 evidence : Bool) : Bool :=
  franchiseOperatedThisYear && franchiseeScope12 && excludesReporterScope12 && evidence

/-- Category-level evidence record: these flags record review, not independent verification. -/
structure EquationEvidence where
  boundaryReviewed : Bool
  exclusionsReviewed : Bool
  methodAndFactorsDocumented : Bool
  dataQualityAndAssumptionsDocumented : Bool
  deriving DecidableEq, Repr

example : cat1 100 1200 1000 = some 120 := by decide
example : cat2 100 1200 1000 = some 120 := by decide
example : cat3 80 250 100 = some 200 := by decide
example : cat4 500 40 1000 = some 20 := by decide
example : cat5 10 250 10 = some 250 := by decide
example : cat6 20 750 10 = some 1500 := by decide
example : cat7 15 200 10 = some 300 := by decide
example : cat8 1000 180 365 = some 493 := by decide
example : cat9 40 50 10 = some 200 := by decide
example : cat10 60 90 10 = some 540 := by decide
example : cat11 100 3650 100 = some 3650 := by decide
example : cat12 40 125 10 = some 500 := by decide
example : cat15 5000 2500 = some 1250 := by decide
example : cat1Boundary true true true true true = true := by decide
example : cat2Boundary true true true true true = true := by decide
example : cat3Boundary true true true true true = true := by decide
example : cat4Boundary true true true true true true = true := by decide
example : cat5Boundary true true true true true = true := by decide
example : cat6Boundary true true true true = true := by decide
example : cat7Boundary true true true = true := by decide
example : cat8Boundary true true true true true = true := by decide
example : cat9Boundary true true true true true = true := by decide
example : cat10Boundary true true true = true := by decide
example : cat11Boundary true true true true true = true := by decide
example : cat12Boundary true true true = true := by decide
example : cat13Boundary true true true true = true := by decide
example : cat14Boundary true true true true = true := by decide
example : cat15Boundary true true true true true = true := by decide

example : cat1 100 12 0 = none := by decide
example : cat1 0 12 100 = some 0 := by decide
example : aggregateEmissions [cat1 100 12 0, cat2 1 1 1] = none := by decide
example : aggregateEmissions [cat1 0 12 100, cat2 1 1 1] = some 1 := by decide

end GlobalESGLean.Standards.GHGProtocol.Scope3Equations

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

/-- Generic activity × factor emissions, flooring after multiplication. -/
def emissions (activity factor scale : Nat) : Nat := activity * factor / scale

/-- Category 1: cradle-to-gate purchased product/service quantity × product factor.
Hierarchy: supplier-specific; hybrid supplier-specific; average-data; spend-based.
Exclude categories 2–8 and emissions from sources owned/controlled by reporter. -/
def cat1 (quantity cradleToGateFactor scale : Nat) : Nat := emissions quantity cradleToGateFactor scale
/-- Reporter attests acquired in reporting year, cradle-to-gate through receipt,
other upstream categories and own scope 1/2 were screened, and factor/data quality evidenced. -/
def cat1Boundary (acquiredThisYear cradleToGate excludesCat2to8 excludesOwnSources evidence : Bool) : Bool :=
  acquiredThisYear && cradleToGate && excludesCat2to8 && excludesOwnSources && evidence

/-- Category 3: purchased fuel/energy consumption × applicable upstream factor.
Separate upstream fuel, generation-fuel, and transmission/distribution components
as applicable; exclude combustion/use already in scopes 1 and 2. -/
def cat3 (consumption upstreamFactor scale : Nat) : Nat := emissions consumption upstreamFactor scale
/-- Attestation that applicable activity (fuel/electricity/steam/heating/cooling)
and upstream components are counted, while scope 1/2 combustion is excluded. -/
def cat3Boundary (purchasedAndConsumed applicableActivity upstreamOnly excludesScope12 evidence : Bool) : Bool :=
  purchasedAndConsumed && applicableActivity && upstreamOnly && excludesScope12 && evidence

/-- Category 4: tonne-distance or service activity × transport/storage factor.
Methods include distance-based, activity-based and spend-based. Products purchased
in reporting year and third-party purchased transport services are in scope. -/
def cat4 (transportActivity transportFactor scale : Nat) : Nat := emissions transportActivity transportFactor scale
/-- Exclude fuel/energy products and upstream supplier-to-tier-1 movements (category 1);
exclude reporter-owned/operated vehicles/facilities. -/
def cat4Boundary (purchasedProductsOrService reportingYear thirdParty excludesFuelEnergy excludesUpstreamOfTier1 evidence : Bool) : Bool :=
  purchasedProductsOrService && reportingYear && thirdParty && excludesFuelEnergy && excludesUpstreamOfTier1 && evidence

/-- Category 5: waste mass by type/treatment × treatment-specific factor.
Waste-type/treatment, activity, and spend methods are source-described families. -/
def cat5 (wasteMass treatmentFactor scale : Nat) : Nat := emissions wasteMass treatmentFactor scale
/-- Third-party treatment of waste generated in owned/controlled operations in year;
exclude reporter-owned/operated treatment (scope 1/2); transport is optional. -/
def cat5Boundary (generatedInYear ownOrControlledOperation thirdPartyTreatment excludesOwnTreatment evidence : Bool) : Bool :=
  generatedInYear && ownOrControlledOperation && thirdPartyTreatment && excludesOwnTreatment && evidence

/-- Category 8: leased-asset operational emissions × leased-period fraction.
The fraction denominator is caller-selected units (e.g. days in year); integer
flooring is intentional. Exclude amounts already reported in scopes 1/2. -/
def cat8 (assetOperationalEmissions leasedPeriod periodScale : Nat) : Nat := emissions assetOperationalEmissions leasedPeriod periodScale
/-- Lessee-only applicability; account only leased portion of reporting year and
screen for scope 1/2 overlap based on consolidation approach. -/
def cat8Boundary (isLessee operatedThisYear leasedPeriodPositive excludesScope12 evidence : Bool) : Bool :=
  isLessee && operatedThisYear && leasedPeriodPositive && excludesScope12 && evidence

/-- Category 11: units sold × lifetime direct-use emissions per unit.
Direct use is minimum; include significant indirect use; lifetime is expected total
for relevant products sold in reporting year. -/
def cat11 (unitsSold lifetimeUsePerUnit scale : Nat) : Nat := emissions unitsSold lifetimeUsePerUnit scale
/-- Attests reporting-year sales, expected full lifetime, direct-use minimum,
assessment of significant indirect use, and evidence/assumptions. -/
def cat11Boundary (soldThisYear lifetime directUse significantIndirectAssessed evidence : Bool) : Bool :=
  soldThisYear && lifetime && directUse && significantIndirectAssessed && evidence

/-- Category 12: units sold × expected end-of-life treatment emissions per unit;
factors/scenarios represent treatment routes and product composition. -/
def cat12 (unitsSold endOfLifePerUnit scale : Nat) : Nat := emissions unitsSold endOfLifePerUnit scale
/-- Expected end-of-life for all products sold in reporting year; waste-treatment
company scope 1/2 emissions included, and treatment scenario/evidence documented. -/
def cat12Boundary (soldThisYear expectedEndOfLife includesTreatmentEvidence : Bool) : Bool :=
  soldThisYear && expectedEndOfLife && includesTreatmentEvidence

/-- Category 15: investee scope 1+2 emissions × reporter proportional share.
Portfolio uses fixed-date or representative annual-average holdings; excludes scope 1/2 overlap. -/
def cat15 (investeeScope12 shareBasisPoints : Nat) : Nat := emissions investeeScope12 shareBasisPoints 10000
/-- Attests profit-motivated investor/financial-service applicability, proportional
allocation, portfolio snapshot/representative average, and scope 1/2 screening. -/
def cat15Boundary (applicable proportionalAllocation portfolioBasis excludesScope12 evidence : Bool) : Bool :=
  applicable && proportionalAllocation && portfolioBasis && excludesScope12 && evidence

/-- Category-level evidence record: these flags record review, not independent verification. -/
structure EquationEvidence where
  boundaryReviewed : Bool
  exclusionsReviewed : Bool
  methodAndFactorsDocumented : Bool
  dataQualityAndAssumptionsDocumented : Bool
  deriving DecidableEq, Repr

example : cat1 100 1200 1000 = 120 := by decide
example : cat3 80 250 100 = 200 := by decide
example : cat4 500 40 1000 = 20 := by decide
example : cat5 10 250 10 = 250 := by decide
example : cat8 1000 180 365 = 493 := by decide
example : cat11 100 3650 100 = 3650 := by decide
example : cat12 40 125 10 = 500 := by decide
example : cat15 5000 2500 = 1250 := by decide
example : cat1Boundary true true true true true = true := by decide
example : cat3Boundary true true true true true = true := by decide
example : cat4Boundary true true true true true true = true := by decide
example : cat5Boundary true true true true true = true := by decide
example : cat8Boundary true true true true true = true := by decide
example : cat11Boundary true true true true true = true := by decide
example : cat12Boundary true true true = true := by decide
example : cat15Boundary true true true true true = true := by decide

end GlobalESGLean.Standards.GHGProtocol.Scope3Equations

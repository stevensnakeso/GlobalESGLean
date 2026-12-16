import GlobalESGLean.Standards.GHGProtocol.Scope3

/-!
# Scope 3 category methods, boundaries, and evidence (GHG Protocol 2011)

Provenance: `/home/user/GlobalESGLean/official_sources/global/GHG_Protocol/GHG_Protocol_Scope_3_Standard.pdf`, SHA256 prefix `c748e35216ae`; World Resources Institute (WRI) and World Business Council for Sustainable Development (WBCSD), 2011 standard, English source. The source defines categories 1–15 and minimum boundaries (notably Table 5.4; category descriptions in §5.5 and methods guidance in later chapters).

This is a bounded compliance-screening model, not a complete emissions calculator. Method constructors summarize source-described approaches and do not imply that every method is suitable in every circumstance. Bool attestations are evidence that the reporter has documented or reviewed a requirement; Lean cannot verify supplier records, physical boundaries, factor quality, or legal interpretation. Optional boundary elements remain distinguished from required minimum boundaries in documentation, not collapsed into arithmetic.
-/
namespace GlobalESGLean.Standards.GHGProtocol.Scope3Categories

open GlobalESGLean.Standards.GHGProtocol.Scope3

/-- Source-faithful families of calculation approaches. Not every family applies to each category. -/
inductive CategoryMethod where
  | supplierSpecific | hybridSupplierSpecific | averageData | spendBased
  | activityBased | fuelBased | distanceBased | wasteTypeTreatment
  | travelSpecific | employeeSurvey | assetSpecific | customerSpecific
  | lifetimeUse | endOfLifeScenario | investmentShare | operationalData
  deriving DecidableEq, Repr, BEq

/-- Whether this source-described method family is relevant to the category. -/
def methodValid : Category → CategoryMethod → Bool
  | .purchasedGoodsServices, .supplierSpecific | .purchasedGoodsServices, .hybridSupplierSpecific
  | .purchasedGoodsServices, .averageData | .purchasedGoodsServices, .spendBased => true
  | .capitalGoods, .supplierSpecific | .capitalGoods, .hybridSupplierSpecific
  | .capitalGoods, .averageData | .capitalGoods, .spendBased => true
  | .fuelEnergyRelated, .fuelBased | .fuelEnergyRelated, .activityBased => true
  | .upstreamTransport, .distanceBased | .upstreamTransport, .spendBased
  | .upstreamTransport, .activityBased => true
  | .waste, .wasteTypeTreatment | .waste, .spendBased | .waste, .activityBased => true
  | .businessTravel, .travelSpecific | .businessTravel, .distanceBased | .businessTravel, .spendBased => true
  | .employeeCommuting, .employeeSurvey | .employeeCommuting, .distanceBased
  | .employeeCommuting, .spendBased => true
  | .upstreamLeasedAssets, .assetSpecific | .upstreamLeasedAssets, .operationalData => true
  | .downstreamTransport, .distanceBased | .downstreamTransport, .spendBased
  | .downstreamTransport, .activityBased => true
  | .processingSoldProducts, .customerSpecific | .processingSoldProducts, .averageData
  | .processingSoldProducts, .activityBased => true
  | .useSoldProducts, .lifetimeUse | .useSoldProducts, .customerSpecific
  | .useSoldProducts, .activityBased => true
  | .endOfLife, .endOfLifeScenario | .endOfLife, .wasteTypeTreatment
  | .endOfLife, .activityBased => true
  | .downstreamLeasedAssets, .assetSpecific | .downstreamLeasedAssets, .operationalData => true
  | .franchises, .operationalData | .franchises, .activityBased => true
  | .investments, .investmentShare | .investments, .operationalData => true
  | _, _ => false

/-- Category-specific audit facts. All fields are explicit attestations, not source-data verification. -/
structure CategoryAssessment where
  category : Category
  method : CategoryMethod
  included : Bool
  /-- Minimum category boundary, including applicability conditions, attested. -/
  minimumBoundaryAttested : Bool
  /-- Out-of-boundary items (including scope 1/2 overlaps) are identified/handled. -/
  exclusionsAndOverlapAttested : Bool
  /-- Reporting-year/time boundary is documented; relevant lifetime categories use lifetime scope. -/
  timeBoundaryAttested : Bool
  /-- Category-specific allocations, assumptions, and estimates are documented. -/
  allocationAndAssumptionsAttested : Bool
  /-- Activity/supplier/customer/investee data and emission-factor provenance are documented. -/
  dataAndFactorEvidenceAttested : Bool
  /-- Data quality, representativeness, and limitations are described. -/
  dataQualityAttested : Bool
  exclusionReasonProvided : Bool
  deriving Repr, DecidableEq

/-- Machine-checkable screening predicate for category boundary and supporting evidence. -/
def categoryAssessmentValid (a : CategoryAssessment) : Prop :=
  methodValid a.category a.method = true ∧
  (if a.included then
    a.minimumBoundaryAttested = true ∧ a.exclusionsAndOverlapAttested = true ∧
    a.timeBoundaryAttested = true ∧ a.allocationAndAssumptionsAttested = true ∧
    a.dataAndFactorEvidenceAttested = true ∧ a.dataQualityAttested = true
   else a.exclusionReasonProvided = true)

instance (a : CategoryAssessment) : Decidable (categoryAssessmentValid a) := by
  unfold categoryAssessmentValid
  infer_instance

/-- Fifteen explicitly reviewed records; function indexing inherits unique/exhaustive category IDs. -/
structure Scope3Assessment where
  records : Category → CategoryAssessment
  identity : ∀ c, (records c).category = c

/-- All 15 categories have a valid method/boundary/evidence assessment or an explained exclusion. -/
def scope3Coverage (s : Scope3Assessment) : Prop :=
  ∀ c, categoryAssessmentValid (s.records c)

/-- Status labels distinguish modeled arithmetic-friendly content from attestation-only guidance. -/
inductive ModelingStatus where
  | boundedMethodAndAttestations | attestationOnly | qualitativeAttestation
  deriving DecidableEq, Repr, BEq

/-- A coverage row is a category and its honest modeling status. -/
structure CoverageRow where
  category : Category
  status : ModelingStatus
  deriving DecidableEq, Repr, BEq

def coverageMatrix : List CoverageRow := [
  ⟨.purchasedGoodsServices, .boundedMethodAndAttestations⟩,
  ⟨.capitalGoods, .boundedMethodAndAttestations⟩,
  ⟨.fuelEnergyRelated, .boundedMethodAndAttestations⟩,
  ⟨.upstreamTransport, .boundedMethodAndAttestations⟩,
  ⟨.waste, .boundedMethodAndAttestations⟩,
  ⟨.businessTravel, .boundedMethodAndAttestations⟩,
  ⟨.employeeCommuting, .boundedMethodAndAttestations⟩,
  ⟨.upstreamLeasedAssets, .attestationOnly⟩,
  ⟨.downstreamTransport, .boundedMethodAndAttestations⟩,
  ⟨.processingSoldProducts, .boundedMethodAndAttestations⟩,
  ⟨.useSoldProducts, .boundedMethodAndAttestations⟩,
  ⟨.endOfLife, .attestationOnly⟩,
  ⟨.downstreamLeasedAssets, .attestationOnly⟩,
  ⟨.franchises, .attestationOnly⟩,
  ⟨.investments, .boundedMethodAndAttestations⟩]

/-- A row exists for each source category (count is decide-checked below). -/
def coverageMatrixCount : Nat := coverageMatrix.length

example : coverageMatrixCount = 15 := by decide
example : methodValid .purchasedGoodsServices .supplierSpecific = true := by decide
example : methodValid .useSoldProducts .lifetimeUse = true := by decide
example : methodValid .investments .distanceBased = false := by decide

/-- Strengthening evidence cannot make a valid included assessment invalid. -/
theorem included_assessment_requires_boundary (a : CategoryAssessment)
    (h : categoryAssessmentValid a) (hi : a.included = true) :
    a.minimumBoundaryAttested = true := by
  rcases h with ⟨_, hrest⟩
  simp [hi] at hrest
  exact hrest.1

/-- Coverage is monotone under replacing any category record by another valid record. -/
theorem scope3Coverage_all (s : Scope3Assessment) (h : scope3Coverage s) (c : Category) :
    categoryAssessmentValid (s.records c) := h c

end GlobalESGLean.Standards.GHGProtocol.Scope3Categories

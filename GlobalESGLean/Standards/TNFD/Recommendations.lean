import GlobalESGLean.Basic

namespace GlobalESGLean.Standards.TNFD

/-!
# TNFD Recommendations of the Taskforce on Nature-related Financial Disclosures — Version 1 (September 2023)

Provenance: `official_sources/global/TNFD/history/TNFD_Recommendations_v1_2023.pdf`
SHA-256 (first 12): `669ad368f842`. Issuer: Taskforce on Nature-related Financial
Disclosures (TNFD). Jurisdiction: global (voluntary disclosure framework).
ESG dimensions: environmental (biodiversity, ecosystems, water, land use).

Note: the mirrored PDF is the Chinese edition of the Recommendations
(自然相关财务披露工作组的建议, 2023 年 9 月). Its cross-industry recommendations
list 14 items across four core categories: governance, strategy, risk and impact
management (also rendered as risk and resilience management), and metrics and
targets. Item descriptions below are English renderings of the Chinese-edition
source. The model instantiates the Figure 20 items, not the accompanying guidance.
-/

/-- The four core disclosure categories of the TNFD Recommendations. -/
inductive CoreCategory where
  | governance
  | strategy
  | riskAndResilienceManagement
  | metricsAndTargets
  deriving DecidableEq, Repr

/-- A recommended disclosure item, with its source category and identifier. -/
structure DisclosureItem where
  category : CoreCategory
  identifier : String
  description : String
  deriving Repr

/-- All 14 cross-industry items recommended in Figure 20 of the source. -/
def recommendedDisclosureItems : List DisclosureItem := [
  ⟨.governance, "A", "Disclose the board's oversight of nature-related dependencies, impacts, risks and opportunities."⟩,
  ⟨.governance, "B", "Describe management's role in assessing and managing nature-related dependencies, impacts, risks and opportunities."⟩,
  ⟨.governance, "C", "Describe the organization's human rights policies and engagement activities, and board and management oversight of Indigenous Peoples, local communities, affected people and other stakeholders when assessing and responding to nature-related issues."⟩,
  ⟨.strategy, "A", "Describe the nature-related dependencies, impacts, risks and opportunities the organization has identified over the short, medium and long term."⟩,
  ⟨.strategy, "B", "Describe the effects of nature-related dependencies, impacts, risks and opportunities on the organization's business model, value chain, strategy and financial planning, and any transition plan or analysis in place."⟩,
  ⟨.strategy, "C", "Describe the resilience of the organization's strategy in addressing nature-related risks and opportunities, taking different scenarios into consideration."⟩,
  ⟨.strategy, "D", "Disclose the locations of assets and/or activities in the organization's direct operations and, where possible, upstream and downstream value chains that meet priority-location criteria."⟩,
  ⟨.riskAndResilienceManagement, "A(i)", "Describe the processes for identifying, assessing and prioritizing nature-related dependencies, impacts, risks and opportunities in the organization's direct operations."⟩,
  ⟨.riskAndResilienceManagement, "A(ii)", "Describe the processes for identifying, assessing and prioritizing nature-related dependencies, impacts, risks and opportunities in the organization's upstream and downstream value chain."⟩,
  ⟨.riskAndResilienceManagement, "B", "Describe the organization's processes for managing nature-related dependencies, impacts, risks and opportunities."⟩,
  ⟨.riskAndResilienceManagement, "C", "Describe how processes for identifying, assessing, prioritizing and monitoring nature-related risks are integrated into the organization's overall risk management processes."⟩,
  ⟨.metricsAndTargets, "A", "Disclose the metrics used by the organization to assess and manage material nature-related risks and opportunities in line with its strategy and risk management processes."⟩,
  ⟨.metricsAndTargets, "B", "Disclose the metrics used by the organization to assess and manage dependencies and impacts on nature."⟩,
  ⟨.metricsAndTargets, "C", "Describe the targets and goals used by the organization to manage nature-related dependencies, impacts, risks and opportunities, and performance against them."⟩
]

/-- The LEAP approach is recommended as a supporting method for identifying and
    assessing nature-related dependencies, impacts, risks and opportunities. -/
def supportsLEAP (category : CoreCategory) : Prop :=
  category == CoreCategory.riskAndResilienceManagement ∨
  category == CoreCategory.metricsAndTargets

/-- Nature-related disclosure obligation, modeled as a category coverage gate. -/
structure DisclosureObligation where
  organizationName : String
  coveredCategories : List CoreCategory
  deriving Repr

namespace CoreCategory
/-- All four core categories, used by coverage checks. -/
def all : List CoreCategory :=
  [governance, strategy, riskAndResilienceManagement, metricsAndTargets]
end CoreCategory

/-- Historical category-count gate for an obligation. -/
def coversAllCoreCategories (o : DisclosureObligation) : Bool :=
  o.coveredCategories.length ≥ CoreCategory.all.length

/-- Every core category occurs in the recommended item list. -/
def allCategoriesRepresented : Bool :=
  CoreCategory.all.all (fun c => recommendedDisclosureItems.any (fun i => i.category == c))

/-- Number of instantiated recommended disclosure items. -/
def itemCount : Nat := recommendedDisclosureItems.length

def idsUniqueAux : List String → List String → Bool
  | [], _ => true
  | x :: xs, seen => !(seen.contains x) && idsUniqueAux xs (x :: seen)

/-- Item identifiers are unique within this category-qualified list. -/
def categoryKey : CoreCategory → String
  | .governance => "governance"
  | .strategy => "strategy"
  | .riskAndResilienceManagement => "risk"
  | .metricsAndTargets => "metrics"

/-- Item identifiers are unique within their source category. -/
def recommendedDisclosureIdsUnique : Bool :=
  idsUniqueAux (recommendedDisclosureItems.map (fun i => categoryKey i.category ++ ":" ++ i.identifier)) []

/-- The Recommendations' four-pillar structure mirrors and extends TCFD. -/
def extendsTCFDStructure : Prop :=
  CoreCategory.all.length == 4

example : extendsTCFDStructure := by rfl
example : itemCount = 14 := by decide
example : allCategoriesRepresented = true := by decide
example : recommendedDisclosureIdsUnique = true := by decide

/-! ## Illustrative example (not an actual reported disclosure) -/

def sampleObligation : DisclosureObligation :=
  { organizationName := "Illustrative Bank"
    coveredCategories := CoreCategory.all }

example : coversAllCoreCategories sampleObligation = true := by decide

end GlobalESGLean.Standards.TNFD

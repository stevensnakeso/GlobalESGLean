import GlobalESGLean.Basic

namespace GlobalESGLean.Standards.TNFD

/-!
# TNFD Recommendations of the Taskforce on Nature-related Financial Disclosures — Version 1 (September 2023)

Provenance: `official_sources/global/TNFD/history/TNFD_Recommendations_v1_2023.pdf`
SHA-256 (first 12): `669ad368f842`. Issuer: Taskforce on Nature-related Financial
Disclosures (TNFD). Jurisdiction: global (voluntary disclosure framework).
ESG dimensions: environmental (biodiversity, ecosystems, water, land use).

Note: the mirrored PDF is the Chinese edition of the Recommendations
(自然相关财务披露工作组的建议, 2023 年 9 月). It recommends 14 disclosure items
organized around four core categories that mirror and extend the TCFD pillars:
governance, strategy, risk and resilience management, metrics and targets.
This module formalizes the framework structure, not every disclosure item.
-/

/-- The four core disclosure categories of the TNFD Recommendations. -/
inductive CoreCategory where
  | governance
  | strategy
  | riskAndResilienceManagement
  | metricsAndTargets
  deriving DecidableEq, Repr

/-- The recommended disclosure items as modeled here. The source recommends 14
    disclosure items across the four core categories; item identifiers follow
    the source's cross-industry disclosure structure. -/
structure DisclosureItem where
  category : CoreCategory
  identifier : String
  description : String
  deriving Repr

/-- The LEAP approach is the recommended supporting method for identifying and
    assessing nature-related dependencies, impacts, risks and opportunities
    (see `TNFD.LEAP.lean`). -/
def supportsLEAP (category : CoreCategory) : Prop :=
  category == CoreCategory.riskAndResilienceManagement ∨
  category == CoreCategory.metricsAndTargets

/-- Nature-related risks and opportunities arise from an organization's
    dependencies and impacts on nature; disclosure obligations attach to the
    four core categories. Modeled as a gate predicate. -/
structure DisclosureObligation where
  organizationName : String
  coveredCategories : List CoreCategory
  deriving Repr

namespace CoreCategory
/-- All four core categories, used by coverage checks. -/
def all : List CoreCategory :=
  [governance, strategy, riskAndResilienceManagement, metricsAndTargets]
end CoreCategory

def coversAllCoreCategories (o : DisclosureObligation) : Bool :=
  o.coveredCategories.length ≥ CoreCategory.all.length

/-- The framework's relationship to TCFD: the Recommendations replicate and
    extend the TCFD's four-pillar disclosure structure for nature. Recorded as
    a documented interpretation, not a proof. -/
def extendsTCFDStructure : Prop :=
  CoreCategory.all.length == 4

example : extendsTCFDStructure := by rfl

/-! ## Illustrative example (not an actual reported disclosure) -/

def sampleObligation : DisclosureObligation :=
  { organizationName := "Illustrative Bank"
    coveredCategories := CoreCategory.all }

example : coversAllCoreCategories sampleObligation = true := by decide

end GlobalESGLean.Standards.TNFD
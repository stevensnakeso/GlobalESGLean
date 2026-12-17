import GlobalESGLean.GRI305Demo
import GlobalESGLean.IndiaBRSRDemo
import GlobalESGLean.IndiaBRSRFormalization
import GlobalESGLean.Standards.SBTi.NetZeroV1_1
import GlobalESGLean.Standards.TNFD.Recommendations
import GlobalESGLean.Standards.PCAF.AssetClasses

open GlobalESGLean

/-- Console demo for India BRSR assurance and quantitative checks. -/
def main : IO Unit := do
  let oldDemo := GlobalESGLean.IndiaBRSR.compliant2024
  let metrics := GlobalESGLean.IndiaBRSRCore.sampleCompliantMetrics
  let evidence := GlobalESGLean.IndiaBRSRCore.sampleEvidence
  IO.println s!"India SEBI BRSR Core formalization, FY {metrics.financialYear.label}"
  IO.println s!"quantitative + evidence checks: {GlobalESGLean.IndiaBRSRCore.selectedChecks metrics evidence}"
  IO.println s!"Scope 1+2 intensity: {GlobalESGLean.IndiaBRSRCore.scope12Intensity metrics} tCO2e / INR crore"
  IO.println s!"zero-revenue intensity: {GlobalESGLean.IndiaBRSRCore.safeScope12Intensity { metrics with revenueINRCrore := 0 }}"
  IO.println s!"invalid-energy sample: {GlobalESGLean.IndiaBRSRCore.numericChecks GlobalESGLean.IndiaBRSRCore.sampleNonCompliantMetrics}"
  IO.println s!"provider-conflict sample: {GlobalESGLean.IndiaBRSRCore.selectedChecks metrics GlobalESGLean.IndiaBRSRCore.sampleNonCompliantEvidence}"
  IO.println s!"legacy assurance demo: {GlobalESGLean.IndiaBRSR.isCompliant oldDemo}"
  IO.println s!"human-audit-items: {GlobalESGLean.IndiaBRSRCore.humanAuditItems.length}"
  IO.println ""
  IO.println "Global standards modules (bounded models; not exhaustive legal interpretations):"
  IO.println "Model scope: only the listed checks and modeled criteria are represented; no claim of complete source coverage."
  IO.println "Source versions: India BRSR Core FY sample; SBTi Net-Zero Standard v1.1 (2023); TNFD Recommendations v1 (2023); PCAF Part A (2022)."
  IO.println "Unverified: legal applicability, completeness against amendments, and source interpretation require human review."
  IO.println s!"SBTi Section 7 criteria matrix: {GlobalESGLean.Standards.SBTi.criteriaMatrix.length} matrix labels, {GlobalESGLean.Standards.SBTi.formalizedCount} formalized; count includes simplified rules; ids unique: {GlobalESGLean.Standards.SBTi.criteriaIdsUnique}"
  IO.println s!"TNFD recommended disclosure items: {GlobalESGLean.Standards.TNFD.recommendedDisclosureItems.length}, all categories represented: {GlobalESGLean.Standards.TNFD.allCategoriesRepresented}"
  IO.println s!"PCAF asset classes modeled: {GlobalESGLean.Standards.PCAF.AssetClasses.modeledCount}; all modeled in the corresponding checklist: {GlobalESGLean.Standards.PCAF.AssetClasses.allModeled}"

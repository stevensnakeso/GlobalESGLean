import GlobalESGLean.GRI305Demo
import GlobalESGLean.IndiaBRSRDemo
import GlobalESGLean.IndiaBRSRFormalization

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

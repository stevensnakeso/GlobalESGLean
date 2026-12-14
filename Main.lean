import GlobalESGLean.GRI305Demo
import GlobalESGLean.IndiaBRSRDemo

open GlobalESGLean

/-- Console demo for the Indian SEBI BRSR Core assurance checks. -/
def main : IO Unit := do
  let compliant := GlobalESGLean.IndiaBRSR.compliant2024
  let noncompliant := GlobalESGLean.IndiaBRSR.noncompliant2024
  IO.println s!"India SEBI BRSR Core demo, year {compliant.period.year}"
  IO.println s!"compliant2024: {GlobalESGLean.IndiaBRSR.isCompliant compliant}"
  IO.println s!"noncompliant2024: {GlobalESGLean.IndiaBRSR.isCompliant noncompliant}"
  IO.println s!"human-audit-items: {GlobalESGLean.IndiaBRSR.humanAuditItems.length}"

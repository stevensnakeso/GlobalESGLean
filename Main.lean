import GlobalESGLean.GRI305Demo

open GlobalESGLean
open GlobalESGLean.GRI305

/-- Console demo: evaluate one compliant and one non-compliant inventory. -/
def main : IO Unit := do
  IO.println s!"GRI 305 demo, year {compliant2024.period.year}"
  IO.println s!"compliant2024: {isCompliant compliant2024}"
  IO.println s!"  total: {compliant2024.disclosedTotalTCO2e} tCO₂e"
  IO.println s!"  intensity: {intensityTCO2ePerRevenueMillion compliant2024} tCO₂e / revenue-million"
  IO.println s!"noncompliant2024: {isCompliant noncompliant2024}"
  IO.println s!"human-audit-items: {humanAuditItems.length}"

import GlobalESGLean.All
import GlobalESGLean.Service.StructuredIO

open GlobalESGLean.Service.StructuredIO

#eval GlobalESGLean.Standards.SBTi.currentVersion.label
#eval validate { schemaVersion := 1, ruleSetVersion := 1, ruleId := "GHG-S1", jurisdiction := "global", subjectId := "demo", measurement := ⟨some 12, .tCO2e⟩, evidenceReference := "report.pdf#p.4" }


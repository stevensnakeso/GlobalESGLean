import GlobalESGLean.All
import GlobalESGLean.Service.StructuredIO

open GlobalESGLean.Service.StructuredIO

/-- Complete transport input supplies all required fields, including applicability provenance. -/
def completeDomainReferenceInput : Request :=
  { schemaVersion := 1, ruleSetVersion := 1, ruleId := "GHG-S1", jurisdiction := "global",
    subjectId := "demo", measurement := ⟨some 12, .tCO2e⟩,
    evidenceReference := "report.pdf#p.4", applicabilitySource := "report.pdf#p.2",
    industry := "manufacturing" }

/-- Missing-input sample deliberately omits applicability provenance. -/
def missingDomainReferenceInput : Request :=
  { schemaVersion := 1, ruleSetVersion := 1, ruleId := "GHG-S1", jurisdiction := "global",
    subjectId := "demo", measurement := ⟨some 12, .tCO2e⟩,
    evidenceReference := "report.pdf#p.4", industry := "manufacturing" }

theorem completeDomainReference_is_ready :
    (validate completeDomainReferenceInput).conclusion = .readyForRuleEvaluation := by decide

theorem completeDomainReference_has_no_issues :
    (validate completeDomainReferenceInput).issues = [] := by decide

theorem missingDomainReference_is_incomplete :
    (validate missingDomainReferenceInput).conclusion = .incomplete := by decide

theorem missingDomainReference_reports_applicability :
    (validate missingDomainReferenceInput).issues = [.missingApplicabilitySource] := by decide

#print completeDomainReference_is_ready
#print missingDomainReference_is_incomplete

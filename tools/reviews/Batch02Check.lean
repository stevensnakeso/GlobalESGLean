import GlobalESGLean.All
import GlobalESGLean.Service.IndiaEnergyDisclosure
import GlobalESGLean.Service.IndiaPATDisclosure
import GlobalESGLean.Service.SBTiCoverageInput
import GlobalESGLean.Validation.BoundTheorems

/-!
# Batch 02 independent code review checks
Anchored to baseline 1a779ed26ffd9df46362d7289f52423269a75884.
Standalone: `PATH="$HOME/.elan/bin:$PATH" lake env lean tools/reviews/Batch02Check.lean`.
These constructed distinguishing cases exercise public intake functions; they are
not claims of full legal applicability or source-evidence validation.
-/

open GlobalESGLean.Service.IndiaEnergyDisclosure
open GlobalESGLean.Service.IndiaPATDisclosure
open GlobalESGLean.Service.SBTiCoverageInput

-- P04: additive mismatch by exactly one, explicit zeros, and mixed units.
example : additiveCheck ⟨some 60, .MWh⟩ [⟨some 10, .MWh⟩, ⟨some 20, .MWh⟩, ⟨some 29, .MWh⟩] = .inconsistent := by decide
example : additiveCheck ⟨some 60, .MWh⟩ [⟨some 0, .MWh⟩, ⟨some 0, .MWh⟩, ⟨some 60, .MWh⟩] = .consistent := by decide
example : additiveCheck ⟨some 60, .MWh⟩ [⟨some 20, .gigajoule⟩, ⟨some 40, .MWh⟩] = .incomparable := by decide
example : additiveCheck ⟨some 0, .MWh⟩ [⟨some 0, .MWh⟩] = .consistent := by decide
example : additiveCheck ⟨some 60, .MWh⟩ [⟨none, .MWh⟩] = .missing "component" := by decide
example : intensity (some 3) (some 0) = none := by decide

-- P06: no-facility/not-achieved has an explicit conflict signal, while
-- not-achieved with an applicable facility is still a reported answer.
example : targetFinding .no .notAchieved = .conflict := by decide
example : targetFinding .yes .notAchieved = .reported := by decide
example : targetFinding .yes .unanswered = .unresolved := by decide
example : facilityFinding .unknown = .unresolved := by decide
example : remedyFinding .yes .notAchieved .explicitlyNone = .notReported := by decide
example : remedyFinding .yes .notAchieved .blank = .unresolved := by decide
example : remedyFinding .no .notAchieved .described = .followUpNotApplicable := by decide
example : remedyApplicability .yes .notAchieved = true := by decide
example : remedyApplicability .yes .achieved = false := by decide
example : remedyFinding .unknown .notAchieved .unknown = .unresolved := by decide
example : remedyFinding .unknown .unanswered .blank = .unresolved := by decide
example : remedyFinding .yes .unanswered .described = .unresolved := by decide

-- P02 C6 intake: complete boundary cross-product for 3999/4000 and
-- exception false/true/unknown at missing coverage, plus explicit 0 and limits.
example : evaluateC6 3999 (some false) none = .notApplicable "below 40% scope-3 share and exception confirmed absent" := by decide
example : evaluateC6 3999 (some true) none = .missingCoverage := by decide
example : evaluateC6 3999 none none = .applicabilityPending := by decide
example : evaluateC6 4000 (some false) none = .missingCoverage := by decide
example : evaluateC6 4000 (some true) none = .missingCoverage := by decide
example : evaluateC6 4000 none none = .missingCoverage := by decide
example : evaluateC6 4000 (some false) (some 0) = .belowThreshold 0 := by decide
example : evaluateC6 4000 (some false) (some 6699) = .belowThreshold 6699 := by decide
example : evaluateC6 4000 (some false) (some 6700) = .sufficient 6700 := by decide
example : evaluateC6 3999 (some false) (some 10001) = .outOfRange 10001 := by decide
example : evaluateC6 10001 (some false) none = .outOfRange 10001 := by decide

-- P02-C6-001 full intake: denominator from reported+excluded, coverage in bp,
-- C4 trigger relationship, zero denominator, missing target method, double counting.
example : c6Denominator (some 8000) (some 2000) = some 10000 := by decide
example : c6Denominator (some 8000) none = none := by decide
example : c6CoverageBp 6699 10000 = some 6699 := by decide
example : c6CoverageBp 6700 10000 = some 6700 := by decide
example : c6CoverageBp 2 3 = some 6666 := by decide
example : c6CoverageBp 5 0 = none := by decide
example : evaluateC6Full (some 8000) (some 2000) (some 6699) (some "absolute") 4000 (some false) = .belowThreshold 6699 := by decide
example : evaluateC6Full (some 8000) (some 2000) (some 6700) (some "absolute") 4000 (some false) = .sufficient 6700 := by decide
example : evaluateC6Full (some 8000) (some 2000) none (some "absolute") 4000 (some false) = .missingCoverage := by decide
example : evaluateC6Full none none (some 6700) (some "absolute") 4000 (some false) = .missingCoverage := by decide
example : evaluateC6Full (some 8000) (some 2000) (some 10001) (some "absolute") 4000 (some false) = .outOfRange 10001 := by decide
example : evaluateC6Full (some 8000) (some 2000) (some 6700) none 4000 (some false) = .undetermined "target method missing" := by decide
example : evaluateC6Full (some 8000) (some 2000) (some 6700) (some "absolute") 3999 none = .applicabilityPending := by decide
example : evaluateC6Full (some 8000) (some 2000) (some 6700) (some "absolute") 3999 (some true) = .sufficient 6700 := by decide
example : evaluateC6Full (some 8000) (some 2000) (some 6700) (some "absolute") 3999 (some false) = .notApplicable "below 40% scope-3 share and exception confirmed absent" := by decide
example : evaluateC6Full (some 6000) (some 4000) (some 6700) (some "absolute") 4000 (some false) = .undetermined "covered volume exceeds reported volume; check double counting" := by decide

-- A6-2 energy: disclosure selection states and positioned detailed evaluation.
open GlobalESGLean.Service.IndiaEnergyDisclosure
example : disclosureState ⟨⟨some 30, .MWh⟩, ⟨some 30, .MWh⟩, [], ⟨some 0, .MWh⟩, [], none⟩ = .notSelected := by decide
example : missingSlots [⟨some 1, .MWh⟩] 3 = ["slot2", "slot3"] := by decide
example : (evaluateDetailed ⟨⟨some 30, .MWh⟩, ⟨some 30, .MWh⟩, [⟨some 10, .MWh⟩, ⟨some 20, .MWh⟩, ⟨some 0, .MWh⟩], ⟨some 0, .MWh⟩, [⟨some 0, .MWh⟩, ⟨some 0, .MWh⟩, ⟨some 0, .MWh⟩], none⟩).length = 3 := by decide
example : (evaluateDetailed ⟨⟨some 30, .MWh⟩, ⟨some 30, .MWh⟩, [⟨some 10, .MWh⟩, ⟨some 20, .MWh⟩, ⟨some 0, .MWh⟩], ⟨some 0, .MWh⟩, [⟨some 0, .MWh⟩, ⟨some 0, .MWh⟩, ⟨some 0, .MWh⟩], some ⟨⟨some 29, .MWh⟩, ⟨some 30, .MWh⟩, [⟨some 10, .MWh⟩, ⟨some 19, .MWh⟩, ⟨some 0, .MWh⟩], ⟨some 0, .MWh⟩, [⟨some 0, .MWh⟩, ⟨some 0, .MWh⟩, ⟨some 0, .MWh⟩], none⟩⟩)[3].year = "previous" := by decide

-- A6-3 PAT: multi-facility records and per-facility answer requirements.
open GlobalESGLean.Service.IndiaPATDisclosure
example : ((evaluatePat002 [⟨"F1", some 2, .yes, some "ev", some "FY24"⟩, ⟨"F2", some 1, .yes, some "ev", some "FY24"⟩] [⟨"F1", "T1", "FY24", some .notAchieved⟩, ⟨"F2", "T2", "FY24", some .achieved⟩]).headD ⟨"", .unresolved, none⟩).finding = .reported := by decide
example : ((evaluatePat002 [⟨"F1", some 2, .yes, some "ev", some "FY24"⟩] [⟨"F1", "T1", "FY24", some .notAchieved⟩, ⟨"F1", "T2", "FY24", some .achieved⟩]).headD ⟨"", .unresolved, none⟩).finding = .conflict := by decide
example : ((evaluatePat001 [⟨"F1", some 2, .yes, none, some "FY24"⟩]).headD ⟨"", .unresolved, none⟩).reason = some "missing evidence reference" := by decide

-- The theorem's own hypotheses explicitly bound the triggered share.
-- Existing pair-validation bound theorems remain available alongside the intake.
#check GlobalESGLean.Validation.BoundTheorems.qualified_near_coverage_bounded
#check GlobalESGLean.Validation.BoundTheorems.qualified_c6_lower

#print axioms GlobalESGLean.Service.SBTiCoverageInput.missing_triggered_coverage_not_qualified

-- A8-r4 independent full PAT cross-product: expected values encode the
-- public mapping, not a replay of the implementation's pattern-match.
example : facilityFinding .yes = .reported := by decide
example : facilityFinding .no = .notReported := by decide
example : facilityFinding .unknown = .unresolved := by decide
example : targetFinding .yes .achieved = .reported := by decide
example : targetFinding .yes .notAchieved = .reported := by decide
example : targetFinding .yes .unanswered = .unresolved := by decide
example : targetFinding .no .achieved = .conflict := by decide
example : targetFinding .no .notAchieved = .conflict := by decide
example : targetFinding .no .unanswered = .followUpNotApplicable := by decide
example : targetFinding .unknown .achieved = .reported := by decide
example : targetFinding .unknown .notAchieved = .reported := by decide
example : targetFinding .unknown .unanswered = .unresolved := by decide
example : evaluateC6 3999 none none = .applicabilityPending := by decide
example : evaluateC6 3999 none (some 0) = .applicabilityPending := by decide
example : evaluateC6 3999 none (some 6699) = .applicabilityPending := by decide
example : evaluateC6 3999 none (some 6700) = .applicabilityPending := by decide
example : evaluateC6 3999 none (some 10000) = .applicabilityPending := by decide
example : evaluateC6 3999 none (some 10001) = .outOfRange 10001 := by decide
example : evaluateC6 3999 (some false) none = .notApplicable "below 40% scope-3 share and exception confirmed absent" := by decide
example : evaluateC6 3999 (some false) (some 0) = .notApplicable "below 40% scope-3 share and exception confirmed absent" := by decide
example : evaluateC6 3999 (some false) (some 6699) = .notApplicable "below 40% scope-3 share and exception confirmed absent" := by decide
example : evaluateC6 3999 (some false) (some 6700) = .notApplicable "below 40% scope-3 share and exception confirmed absent" := by decide
example : evaluateC6 3999 (some false) (some 10000) = .notApplicable "below 40% scope-3 share and exception confirmed absent" := by decide
example : evaluateC6 3999 (some false) (some 10001) = .outOfRange 10001 := by decide
example : evaluateC6 3999 (some true) none = .missingCoverage := by decide
example : evaluateC6 3999 (some true) (some 0) = .belowThreshold 0 := by decide
example : evaluateC6 3999 (some true) (some 6699) = .belowThreshold 6699 := by decide
example : evaluateC6 3999 (some true) (some 6700) = .sufficient 6700 := by decide
example : evaluateC6 3999 (some true) (some 10000) = .sufficient 10000 := by decide
example : evaluateC6 3999 (some true) (some 10001) = .outOfRange 10001 := by decide
example : evaluateC6 4000 none none = .missingCoverage := by decide
example : evaluateC6 4000 none (some 0) = .belowThreshold 0 := by decide
example : evaluateC6 4000 none (some 6699) = .belowThreshold 6699 := by decide
example : evaluateC6 4000 none (some 6700) = .sufficient 6700 := by decide
example : evaluateC6 4000 none (some 10000) = .sufficient 10000 := by decide
example : evaluateC6 4000 none (some 10001) = .outOfRange 10001 := by decide
example : evaluateC6 4000 (some false) none = .missingCoverage := by decide
example : evaluateC6 4000 (some false) (some 0) = .belowThreshold 0 := by decide
example : evaluateC6 4000 (some false) (some 6699) = .belowThreshold 6699 := by decide
example : evaluateC6 4000 (some false) (some 6700) = .sufficient 6700 := by decide
example : evaluateC6 4000 (some false) (some 10000) = .sufficient 10000 := by decide
example : evaluateC6 4000 (some false) (some 10001) = .outOfRange 10001 := by decide
example : evaluateC6 4000 (some true) none = .missingCoverage := by decide
example : evaluateC6 4000 (some true) (some 0) = .belowThreshold 0 := by decide
example : evaluateC6 4000 (some true) (some 6699) = .belowThreshold 6699 := by decide
example : evaluateC6 4000 (some true) (some 6700) = .sufficient 6700 := by decide
example : evaluateC6 4000 (some true) (some 10000) = .sufficient 10000 := by decide
example : evaluateC6 4000 (some true) (some 10001) = .outOfRange 10001 := by decide

-- Boundary-order probes: range errors win over under-threshold applicability;
-- a target of 6699 vs 6700 distinguishes adjacent states.
example : evaluateC6 3999 (some false) (some 10001) = .outOfRange 10001 := by decide
example : evaluateC6 4000 (some false) (some 6699) = .belowThreshold 6699 := by decide
example : evaluateC6 4000 (some false) (some 6700) = .sufficient 6700 := by decide
example : additiveCheck ⟨some 10, .MWh⟩ [] = .notDisclosed := by decide
example : fixedPartsCheck ⟨some 60, .MWh⟩ [⟨some 10, .MWh⟩, ⟨some 50, .MWh⟩] 3 = .missing "fixed-components(expected 3, got 2)" := by decide
example : fixedPartsCheck ⟨some 60, .MWh⟩ [⟨some 10, .MWh⟩, ⟨some 20, .gigajoule⟩, ⟨some 30, .MWh⟩] 3 = .incomparable := by decide

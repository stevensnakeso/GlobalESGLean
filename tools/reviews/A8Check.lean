import GlobalESGLean.All

/-!
# A8 independent check cases (re-runnable)

Anchored source version: ff3767fa61124b97783984365d4f3c8bb6ddca9d (the code
version these cases exercise). Review-material version: the commit that adds
this file. Run with:

    cd <repo> && lake env lean tools/reviews/A8Check.lean

These are the independent distinguishing cases recorded in
docs/coverage/reviews/regression.md. They are NOT part of the library build;
they verify behaviour of the committed declarations only.
-/

open GlobalESGLean.Standards.SBTi
open GlobalESGLean.Service.IndiaBRSRFlow
open GlobalESGLean.Standards.PCAF.PartA

-- P01/P02 C4-C6 boundary cases (5% caps + coverage thresholds).
example : nearTermScope3CoverageSatisfied
    { sampleNearTermTarget with scopes := [Scope.scope1, Scope.scope2, Scope.scope3], coverageBp := 6700 } = true := by decide
example : nearTermScope3CoverageSatisfied
    { sampleNearTermTarget with scopes := [Scope.scope1, Scope.scope2, Scope.scope3], coverageBp := 6699 } = false := by decide
example : scope3Mandatory 4000 = true := by decide
example : scope3Mandatory 3999 = false := by decide

-- P03 C7 long-term coverage boundary.
example : longTermScope3CoverageSatisfied
    { sampleLongTermScope3Target with coverageBp := 9000 } = true := by decide
example : longTermScope3CoverageSatisfied
    { sampleLongTermScope3Target with coverageBp := 8999 } = false := by decide

-- P04 India energy: renewable exceeding total is a failed computed verdict.
example : (evaluate { GlobalESGLean.Service.IndiaBRSRFlow.sample with value := some 101 }).verdict.state
    = GlobalESGLean.Assessment.VerdictState.failed := by decide
example : (evaluate { GlobalESGLean.Service.IndiaBRSRFlow.sample with value := some 101 }).verdict.origin
    = GlobalESGLean.Assessment.ConclusionOrigin.computed := by decide
example : (evaluate { GlobalESGLean.Service.IndiaBRSRFlow.sample with value := some 100 }).verdict.state
    = GlobalESGLean.Assessment.VerdictState.passed := by decide

-- P05 PCAF denominator kind mismatch is rejected.
def wrongKind : Exposure :=
  { GlobalESGLean.Standards.PCAF.PartA.sample with suppliedDenominatorKind := DenominatorKind.evic }
example : verifiedFinanced12Bool wrongKind = false := by decide
example : displayTonnes ⟨42, 0⟩ = none := by decide
example : displayTonnes ⟨0, 7⟩ = some 0 := by decide
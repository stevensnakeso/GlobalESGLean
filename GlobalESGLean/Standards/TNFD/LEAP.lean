import GlobalESGLean.Basic

namespace GlobalESGLean.Standards.TNFD

/-!
# TNFD LEAP Guidance — Version 2 (2023)

Provenance: `official_sources/global/TNFD/history/TNFD_LEAP_Guidance_v2_2023.pdf`
SHA-256 (first 12): `19097f8ce671`. Issuer: Taskforce on Nature-related Financial
Disclosures (TNFD). Jurisdiction: global (guidance for the LEAP approach).
ESG dimensions: environmental (biodiversity, ecosystems).

LEAP (Locate, Evaluate, Assess, Prepare) is the integrated assessment approach
recommended by the TNFD for identifying and assessing nature-related
dependencies, impacts, risks and opportunities. The guidance describes a
scoping step, a working-hypothesis generation step, and the four phases.
This module models the phase structure and the phase-gating logic.

Provenance note: although the mirrored filename says `2023`, the document's
own cover states "Version 2.0 — October 2026". The filename appears to
reflect an earlier draft or the mirror naming, not the edition date.
-/

/-- The four LEAP phases, in assessment order. -/
inductive LEAPPhase where
  | locate
  | evaluate
  | assess
  | prepare
  deriving DecidableEq, Repr

/-- LEAP phases in canonical order. -/
def leapPhaseOrder : List LEAPPhase :=
  [LEAPPhase.locate, LEAPPhase.evaluate, LEAPPhase.assess, LEAPPhase.prepare]

/-- A LEAP assessment record: which phases have been completed. -/
structure LEAPAssessment where
  completedPhases : List LEAPPhase
  workingHypothesisGenerated : Bool
  deriving Repr

/-- The phases strictly preceding `phase` in the canonical order. -/
def earlierPhases (phase : LEAPPhase) : List LEAPPhase :=
  leapPhaseOrder.takeWhile (fun p => p != phase)

/-- Phase gating (executable): every phase strictly preceding `phase` has been
    completed. -/
def phaseGateSatisfied (a : LEAPAssessment) (phase : LEAPPhase) : Bool :=
  (earlierPhases phase).all a.completedPhases.contains

/-- `labelsComplete` records phase-label coverage only; it does not assert that
    Locate produced the substantive working hypothesis. -/
def labelsComplete (a : LEAPAssessment) : Bool :=
  leapPhaseOrder.all a.completedPhases.contains

/-- Substantive readiness for Locate requires both its phase label and the
    working hypothesis described by TNFD's LEAP guidance. -/
def substantivelyReady (a : LEAPAssessment) : Bool :=
  a.completedPhases.contains LEAPPhase.locate && a.workingHypothesisGenerated

/-- Locate is substantively complete only when its label and working hypothesis
    are both present; a phase label alone is insufficient. -/
def locatePhaseComplete (a : LEAPAssessment) : Bool :=
  substantivelyReady a

/-- Once Locate and Evaluate labels are recorded the model allows entry to Assess;
    this progression gate is distinct from verifying the working hypothesis. -/
def canEnterAssess (a : LEAPAssessment) : Bool :=
  a.completedPhases.contains LEAPPhase.locate &&
  a.completedPhases.contains LEAPPhase.evaluate

/-- All four phase labels allow preparation of disclosures in this phase-coverage
    model; this does not certify evidence completeness or substantive readiness. -/
def canPrepareDisclosures (a : LEAPAssessment) : Bool :=
  labelsComplete a

/-! ## Illustrative example (not an actual assessment) -/

def sampleAssessment : LEAPAssessment :=
  { completedPhases := [LEAPPhase.locate, LEAPPhase.evaluate]
    workingHypothesisGenerated := true }

def labelsWithoutHypothesis : LEAPAssessment :=
  { completedPhases := leapPhaseOrder, workingHypothesisGenerated := false }

def labelsAndHypothesis : LEAPAssessment :=
  { completedPhases := leapPhaseOrder, workingHypothesisGenerated := true }

def hypothesisWithoutLocateLabel : LEAPAssessment :=
  { completedPhases := [LEAPPhase.evaluate], workingHypothesisGenerated := true }

example : earlierPhases LEAPPhase.assess = [LEAPPhase.locate, LEAPPhase.evaluate] := by decide
example : phaseGateSatisfied sampleAssessment LEAPPhase.assess = true := by decide
example : canEnterAssess sampleAssessment = true := by decide
example : canPrepareDisclosures sampleAssessment = false := by decide
example : labelsComplete labelsWithoutHypothesis = true := by decide
example : locatePhaseComplete labelsWithoutHypothesis = false := by decide
example : canEnterAssess labelsWithoutHypothesis = true := by decide
example : canPrepareDisclosures labelsWithoutHypothesis = true := by decide
example : labelsComplete sampleAssessment = false := by decide
example : substantivelyReady labelsAndHypothesis = true := by decide
example : locatePhaseComplete labelsAndHypothesis = true := by decide
example : substantivelyReady hypothesisWithoutLocateLabel = false := by decide
example : labelsComplete hypothesisWithoutLocateLabel = false := by decide

end GlobalESGLean.Standards.TNFD
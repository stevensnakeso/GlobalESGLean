import GlobalESGLean.Shared.TextEvidence

/-! # India PAT disclosure intake
Provenance: SEBI BRSR Format 2021, Section C Principle 6 Essential Indicator 2 (p.22). This bounded tri-state model distinguishes an explicit answer from absent evidence; it is a disclosure-screening aid, not a determination of PAT legal applicability.
-/
namespace GlobalESGLean.Service.IndiaPATDisclosure

inductive Answer (α : Type) where
  | provided (value : α)
  | notProvided
  deriving DecidableEq, Repr

inductive Facility where
  | yes | no | unknown
  deriving DecidableEq, Repr

inductive TargetResult where
  | achieved | notAchieved | unanswered
  deriving DecidableEq, Repr

inductive Remedy where
  | described | explicitlyNone | unknown | blank
  deriving DecidableEq, Repr

inductive Finding where
  | reported | notReported | unresolved | conflict | followUpNotApplicable
  deriving DecidableEq, Repr

def facilityFinding : Facility → Finding
  | .yes => .reported
  | .no => .notReported
  | .unknown => .unresolved

def targetFinding (facility : Facility) (target : TargetResult) : Finding :=
  match facility, target with
  | .no, .notAchieved => .conflict
  | .no, .unanswered => .followUpNotApplicable
  | .no, .achieved => .notReported
  | _, .achieved | _, .notAchieved => .reported
  | _, .unanswered => .unresolved

/-- The remedial question arises only for a designated facility with a not-achieved
    result. The source condition "if any" is preserved: an explicit "none" is an
    answer, not a failure. -/
def remedyApplicability (facility : Facility) (target : TargetResult) : Bool :=
  facility == .yes && target == .notAchieved

def remedyFinding (facility : Facility) (target : TargetResult) (r : Remedy) : Finding :=
  if not (remedyApplicability facility target) then .followUpNotApplicable
  else match r with
    | .described => .reported
    | .explicitlyNone => .notReported
    | .unknown | .blank => .unresolved

#guard facilityFinding .yes = .reported
#guard facilityFinding .no = .notReported
#guard facilityFinding .unknown = .unresolved
#guard targetFinding .yes .achieved = .reported
#guard targetFinding .yes .notAchieved = .reported
#guard targetFinding .yes .unanswered = .unresolved
#guard targetFinding .no .notAchieved = .conflict
#guard targetFinding .no .unanswered = .followUpNotApplicable
#guard targetFinding .no .achieved = .notReported
#guard remedyApplicability .yes .notAchieved = true
#guard remedyApplicability .no .notAchieved = false
#guard remedyApplicability .yes .achieved = false
#guard remedyFinding .yes .notAchieved .described = .reported
#guard remedyFinding .yes .notAchieved .explicitlyNone = .notReported
#guard remedyFinding .no .notAchieved .described = .followUpNotApplicable
#guard remedyFinding .yes .achieved .described = .followUpNotApplicable
#guard remedyFinding .yes .unanswered .described = .followUpNotApplicable
#guard remedyFinding .yes .notAchieved .blank = .unresolved

end GlobalESGLean.Service.IndiaPATDisclosure

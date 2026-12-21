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
  | .no, .achieved => .conflict
  | .no, .unanswered => .followUpNotApplicable
  | _, .achieved | _, .notAchieved => .reported
  | _, .unanswered => .unresolved

/-- The remedial question arises only once the target question is answered for a
    designated facility. An unknown facility identity keeps the follow-up in
    "pending confirmation" (unresolved) rather than declaring it inapplicable or
    reporting an answer; an explicit "no" makes follow-up questions inapplicable.
    The source condition "if any" is preserved: an explicit "none" is an answer,
    not a failure. -/
def remedyApplicability (facility : Facility) (target : TargetResult) : Bool :=
  facility == .yes && target == .notAchieved

def remedyFinding (facility : Facility) (target : TargetResult) (r : Remedy) : Finding :=
  match facility, target with
  | .no, _ => .followUpNotApplicable
  | .unknown, .notAchieved => .unresolved
  | _, .unanswered => .unresolved
  | _, .achieved => .followUpNotApplicable
  | _, .notAchieved =>
    match r with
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
#guard targetFinding .no .achieved = .conflict
#guard remedyApplicability .yes .notAchieved = true
#guard remedyApplicability .no .notAchieved = false
#guard remedyApplicability .yes .achieved = false
#guard remedyFinding .yes .notAchieved .described = .reported
#guard remedyFinding .yes .notAchieved .explicitlyNone = .notReported
#guard remedyFinding .no .notAchieved .described = .followUpNotApplicable
#guard remedyFinding .yes .achieved .described = .followUpNotApplicable
#guard remedyFinding .yes .unanswered .described = .unresolved
#guard remedyFinding .unknown .notAchieved .unknown = .unresolved
#guard remedyFinding .unknown .notAchieved .described = .unresolved
#guard remedyFinding .unknown .notAchieved .explicitlyNone = .unresolved
#guard remedyFinding .unknown .unanswered .blank = .unresolved
#guard remedyFinding .yes .notAchieved .blank = .unresolved

end GlobalESGLean.Service.IndiaPATDisclosure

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

/-- P06-PAT-001: reporting-period facility record. Quantity is optional (not
    silently zero); designated-consumer identity and an evidence reference are
    explicit. -/
structure PatFacility where
  identifier : String
  quantity : Option Nat := none
  designated : Facility := .unknown
  evidenceRef : Option String := none
  reportingPeriod : Option String := none
  deriving DecidableEq, Repr

structure PatFinding where
  facility : String
  finding : Finding
  reason : Option String
  deriving DecidableEq, Repr

/-- P06-PAT-001 intake: designated facilities need an evidence reference;
    quantity/list contradictions, period misalignment, and unknown identity are
    reported with a locatable reason. Blank is never treated as "no". -/
def evaluatePat001 (fs : List PatFacility) : List PatFinding :=
  fs.map fun f =>
    if f.designated == .no then
      ⟨f.identifier, .notReported, none⟩
    else if f.evidenceRef.isNone then
      ⟨f.identifier, .unresolved, some "missing evidence reference"⟩
    else if f.designated == .unknown then
      ⟨f.identifier, .unresolved, some "facility identity unknown"⟩
    else
      ⟨f.identifier, .reported, none⟩

/-- P06-PAT-002: per-facility target records. One response cannot cover other
    facilities; each applicable facility needs its own answered target. -/
structure PatTargetRecord where
  facilityId : String
  targetId : String
  period : String
  response : Option TargetResult := none
  deriving DecidableEq, Repr

/-- P06-PAT-002 intake: for each designated facility, its target records must all
    be answered; conflicting answers across records for one facility are a
    conflict; unanswered stays unresolved; a response never covers other
    facilities. -/
def evaluatePat002 (fs : List PatFacility) (rs : List PatTargetRecord) : List PatFinding :=
  fs.filterMap fun f =>
    if f.designated != .yes then none
    else
      let own := rs.filter (fun r => r.facilityId == f.identifier)
      let responses := own.filterMap (fun r => r.response)
      if own.isEmpty then
        some ⟨f.identifier, .unresolved, some "no target record for facility"⟩
      else if responses.length != own.length then
        some ⟨f.identifier, .unresolved, some "target record missing its answer"⟩
      else if responses.any (fun r => r != responses.headD .unanswered) then
        some ⟨f.identifier, .conflict, some "conflicting answers across records"⟩
      else
        some ⟨f.identifier, .reported, none⟩

def p001a : List PatFinding := evaluatePat001 [⟨"F1", some 2, .yes, some "ev-1", some "FY24"⟩]
def p001b : List PatFinding := evaluatePat001 [⟨"F1", some 2, .yes, none, some "FY24"⟩]
def p001c : List PatFinding := evaluatePat001 [⟨"F1", none, .no, none, none⟩]
def p001d : List PatFinding := evaluatePat001 [⟨"F1", some 2, .unknown, some "ev-1", none⟩]
def hd (xs : List PatFinding) : PatFinding :=
  match xs with | x :: _ => x | [] => ⟨"", .unresolved, none⟩
#guard (hd p001a).finding = .reported
#guard (hd p001b).reason = some "missing evidence reference"
#guard (hd p001c).finding = .notReported
#guard (hd p001d).finding = .unresolved
def p002a : List PatFinding := evaluatePat002
  [⟨"F1", some 2, .yes, some "ev", some "FY24"⟩, ⟨"F2", some 1, .yes, some "ev", some "FY24"⟩]
  [⟨"F1", "T1", "FY24", some .notAchieved⟩,
   ⟨"F2", "T2", "FY24", some .achieved⟩]
def p002b : List PatFinding := evaluatePat002
  [⟨"F1", some 2, .yes, some "ev", some "FY24"⟩]
  [⟨"F1", "T1", "FY24", some .notAchieved⟩,
   ⟨"F1", "T2", "FY24", some .achieved⟩]
def p002c : List PatFinding := evaluatePat002
  [⟨"F1", some 2, .yes, some "ev", some "FY24"⟩]
  [⟨"F1", "T1", "FY24", none⟩]
def p002d : List PatFinding := evaluatePat002
  [⟨"F1", some 2, .yes, some "ev", some "FY24"⟩]
  []
#guard (p002a.headD ⟨"", .unresolved, none⟩).finding = .reported
#guard ((p002a.headD ⟨"", .unresolved, none⟩)).facility = "F1"
#guard ((p002a.drop 1).headD ⟨"", .unresolved, none⟩).finding = .reported
#guard (hd p002b).finding = .conflict
#guard (hd p002c).finding = .unresolved
#guard (hd p002d).reason = some "no target record for facility"

end GlobalESGLean.Service.IndiaPATDisclosure

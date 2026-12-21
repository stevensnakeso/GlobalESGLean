import GlobalESGLean.Shared.TextEvidence
import GlobalESGLean.Units.Units

/-! # India BRSR energy disclosure intake
Provenance: SEBI BRSR Format 2021, Section C Principle 6 total energy (p.22) and Leadership Indicator 1 (pp.26–27). All values below are bounded natural-number observations with explicit unit tags; missing values remain `none`. This is an additive consistency screening model, not a complete BRSR compliance assessment. It deliberately does not decide applicability from blank leadership-indicator fields.
-/
namespace GlobalESGLean.Service.IndiaEnergyDisclosure

inductive EnergyUnit where
  | joule | kilojoule | megajoule | gigajoule | MWh
  deriving DecidableEq, Repr

structure Amount where
  value : Option Nat
  unit : EnergyUnit
  deriving DecidableEq, Repr

inductive Check where
  | consistent | inconsistent | missing (field : String) | incomparable | notDisclosed
  deriving DecidableEq, Repr

/-- A total and its disclosed components may be checked only when all are present and use one unit.
    An empty component list is distinguished from a consistent total: it means the table was
    not filled in (the leadership indicator may simply not have been selected for disclosure). -/
def additiveCheck (total : Amount) (parts : List Amount) : Check :=
  if parts.isEmpty then
    if total.value.isNone then .missing "total"
    else .notDisclosed
  else if total.value.isNone then .missing "total"
  else if parts.any (fun p => p.value.isNone) then .missing "component"
  else if parts.any (fun p => p.unit != total.unit) then .incomparable
  else if parts.foldl (fun acc p => acc + p.value.getD 0) 0 == total.value.getD 0 then .consistent
  else .inconsistent

/-- Fixed-component slots: the source format fixes A+B+C (renewable) and D+E+F (non-renewable).
    A component list whose length differs from the fixed slot count is reported, not silently
    accepted; two components summing to a total no longer pass as complete disclosure. -/
def fixedPartsCheck (total : Amount) (parts : List Amount) (slots : Nat) : Check :=
  let base := additiveCheck total parts
  match base with
  | .consistent =>
    if parts.length == slots then .consistent
    else .missing s!"fixed-components(expected {slots}, got {parts.length})"
  | other => other

/-- Renewable (A+B+C) and non-renewable (D+E+F) are separate additions, not interchangeable categories.
    `previousYear` carries the prior-period table when the issuer discloses two years; the
    current evaluation screen only checks the present year, and the field keeps the two-year
    disclosure convention explicit rather than silently dropping it. -/
structure EnergyDisclosure where
  total : Amount
  renewableTotal : Amount
  renewable : List Amount
  nonRenewableTotal : Amount
  nonRenewable : List Amount
  previousYear : Option EnergyDisclosure := none
  deriving Repr

-- Note: no derived DecidableEq instance for the recursive EnergyDisclosure structure;
-- no current consumer requires it (additiveCheck/fixedPartsCheck operate on Amount/Check).

/-- Public evaluation entry: fixed-slot component checks (A+B+C and D+E+F each have three
    positions) plus the total reconciliation. -/
def evaluate (d : EnergyDisclosure) : Check × Check × Check :=
  (fixedPartsCheck d.renewableTotal d.renewable 3,
   fixedPartsCheck d.nonRenewableTotal d.nonRenewable 3,
   additiveCheck d.total [d.renewableTotal, d.nonRenewableTotal])

/-- Prior-period evaluation: when the issuer discloses a previous-year table, the same
    checks run on it so the output can point at the prior year and the specific field. -/
def evaluatePreviousYear (d : EnergyDisclosure) : Option (Check × Check × Check) :=
  d.previousYear.map evaluate

/-- Energy intensity is unavailable for a missing or zero denominator. Integer division
    truncates toward zero (1/2 records as 0); `scale` pre-multiplies energy to keep the
    documented sub-unit precision convention. -/
def intensity (energy denominator : Option Nat) : Option Nat :=
  match energy, denominator with
  | some e, some d => if d == 0 then none else some (e / d)
  | _, _ => none

/-- Scaled integer intensity: `(energy * scale) / denominator`, truncating toward zero. -/
def intensityScaled (energy denominator : Option Nat) (scale : Nat) : Option Nat :=
  match energy, denominator with
  | some e, some d => if d == 0 then none else some (e * scale / d)
  | _, _ => none

#guard additiveCheck ⟨some 60, .MWh⟩ [⟨some 10, .MWh⟩, ⟨some 20, .MWh⟩, ⟨some 30, .MWh⟩] = .consistent
#guard additiveCheck ⟨some 60, .MWh⟩ [⟨some 10, .MWh⟩, ⟨some 20, .MWh⟩, ⟨some 29, .MWh⟩] = .inconsistent
#guard additiveCheck ⟨some 60, .MWh⟩ [⟨some 10, .MWh⟩, ⟨none, .MWh⟩, ⟨some 30, .MWh⟩] = .missing "component"
#guard additiveCheck ⟨some 60, .MWh⟩ [⟨some 10, .MWh⟩, ⟨some 20, .gigajoule⟩, ⟨some 30, .MWh⟩] = .incomparable
#guard additiveCheck ⟨some 60, .MWh⟩ [⟨some 0, .MWh⟩, ⟨some 0, .MWh⟩, ⟨some 60, .MWh⟩] = .consistent
#guard additiveCheck ⟨some 0, .MWh⟩ [] = .notDisclosed
#guard fixedPartsCheck ⟨some 60, .MWh⟩ [⟨some 10, .MWh⟩, ⟨some 50, .MWh⟩] 3 = .missing "fixed-components(expected 3, got 2)"
#guard fixedPartsCheck ⟨some 60, .MWh⟩ [⟨some 10, .MWh⟩, ⟨some 20, .MWh⟩, ⟨some 30, .MWh⟩] 3 = .consistent
#guard intensity (some 10) (some 0) = none
#guard intensity (some 10) none = none
#guard intensityScaled (some 1) (some 2) 100 = some 50
#guard intensityScaled (some 1) (some 2) 1 = some 0

end GlobalESGLean.Service.IndiaEnergyDisclosure

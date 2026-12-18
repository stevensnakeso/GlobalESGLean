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
  | consistent | inconsistent | missing (field : String) | incomparable
  deriving DecidableEq, Repr

/-- A total and its disclosed components may be checked only when all are present and use one unit. -/
def additiveCheck (total : Amount) (parts : List Amount) : Check :=
  if total.value.isNone then .missing "total"
  else if parts.any (fun p => p.value.isNone) then .missing "component"
  else if parts.any (fun p => p.unit != total.unit) then .incomparable
  else if parts.foldl (fun acc p => acc + p.value.getD 0) 0 == total.value.getD 0 then .consistent
  else .inconsistent

/-- Renewable (A+B+C) and non-renewable (D+E+F) are separate additions, not interchangeable categories. -/
structure EnergyDisclosure where
  total : Amount
  renewableTotal : Amount
  renewable : List Amount
  nonRenewableTotal : Amount
  nonRenewable : List Amount
  deriving DecidableEq, Repr

def evaluate (d : EnergyDisclosure) : Check × Check × Check :=
  (additiveCheck d.renewableTotal d.renewable,
   additiveCheck d.nonRenewableTotal d.nonRenewable,
   additiveCheck d.total [d.renewableTotal, d.nonRenewableTotal])

/-- Energy intensity is unavailable for a missing or zero denominator. -/
def intensity (energy denominator : Option Nat) : Option Nat :=
  match energy, denominator with
  | some e, some d => if d == 0 then none else some (e / d)
  | _, _ => none

#guard additiveCheck ⟨some 60, .MWh⟩ [⟨some 10, .MWh⟩, ⟨some 20, .MWh⟩, ⟨some 30, .MWh⟩] = .consistent
#guard additiveCheck ⟨some 60, .MWh⟩ [⟨some 10, .MWh⟩, ⟨some 20, .MWh⟩, ⟨some 29, .MWh⟩] = .inconsistent
#guard additiveCheck ⟨some 60, .MWh⟩ [⟨some 10, .MWh⟩, ⟨none, .MWh⟩, ⟨some 30, .MWh⟩] = .missing "component"
#guard additiveCheck ⟨some 60, .MWh⟩ [⟨some 10, .MWh⟩, ⟨some 20, .gigajoule⟩, ⟨some 30, .MWh⟩] = .incomparable
#guard additiveCheck ⟨some 60, .MWh⟩ [⟨some 0, .MWh⟩, ⟨some 0, .MWh⟩, ⟨some 60, .MWh⟩] = .consistent
#guard intensity (some 10) (some 0) = none
#guard intensity (some 10) none = none

end GlobalESGLean.Service.IndiaEnergyDisclosure

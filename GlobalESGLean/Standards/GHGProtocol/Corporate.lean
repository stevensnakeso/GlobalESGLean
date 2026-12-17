import GlobalESGLean.Basic

/-!
# Corporate Accounting and Reporting Standard (revised edition, 2004)
Source: official_sources/global/GHG_Protocol/GHG_Protocol_Corporate_Standard.pdf
SHA256: cfcda4dd20a0 (prefix from SHA256SUMS.txt). Issuers: WRI/WBCSD.
Jurisdiction: global. ESG dimensions: environmental, governance.
Selected chapters 1–5 and 9: organizational/operational boundaries, principles,
base-year recalculation and gross reporting. Integer tonnes and basis-point equity
shares are bounded interpretations; documentary evidence is attested, not verified.
The 2004 six-gas inventory is versioned here, not silently updated to later gas lists.
-/
namespace GlobalESGLean.Standards.GHGProtocol.Corporate

/-- Organizational boundary alternatives; the two control variants are distinguished. -/
inductive Consolidation where
  | equityShare | financialControl | operationalControl
  deriving DecidableEq, Repr

/-- Operational scope classification; purchased energy here is consumed by the reporter. -/
inductive Scope where
  | direct | purchasedEnergy | otherIndirect
  deriving DecidableEq, Repr

/-- Facility-level gross tonnes and documented ownership/control facts. -/
structure Facility where
  grossTCO2e : Nat
  equityBasisPoints : Nat
  financialControl : Bool
  operationalControl : Bool
  deriving Repr

/-- Ownership fractions are between zero and 100 percent. -/
def ValidFacility (f : Facility) : Prop := f.equityBasisPoints ≤ 10000

/-- Equity-share attribution floors after multiplication; control attributes 100% or zero. -/
def attributed (a : Consolidation) (f : Facility) : Nat :=
  match a with
  | .equityShare => f.grossTCO2e * f.equityBasisPoints / 10000
  | .financialControl => if f.financialControl then f.grossTCO2e else 0
  | .operationalControl => if f.operationalControl then f.grossTCO2e else 0

/-- Checked equity-share result: invalid ownership inputs are never reportable. -/
def verifiedEquityAttribution (f : Facility) : Option Nat :=
  if f.equityBasisPoints ≤ 10000 then some (attributed .equityShare f) else none

/-- Equity-share emissions on a valid facility do not exceed its declared gross emissions. -/
theorem checkedEquity_bound (f : Facility) (h : ValidFacility f) :
    attributed .equityShare f ≤ f.grossTCO2e := by
  dsimp [attributed, ValidFacility] at *
  have hp := Nat.mul_le_mul_left f.grossTCO2e h
  apply (Nat.div_le_iff_le_mul (by decide)).2
  omega

/-- Valid zero-share is reportable, full share reaches but cannot exceed gross. -/
example : verifiedEquityAttribution ⟨100, 0, false, false⟩ = some 0 := by decide
example : verifiedEquityAttribution ⟨100, 10000, false, false⟩ = some 100 := by decide
/-- Invalid 10001 and 20000 bp ownership is not reportable. -/
example : verifiedEquityAttribution ⟨100, 10001, false, false⟩ = none := by decide
example : verifiedEquityAttribution ⟨100, 20000, false, false⟩ = none := by decide

/-- Owned/controlled sources are direct; acquired consumed energy is Scope 2 otherwise. -/
def classify (ownedOrControlled acquiredConsumedEnergy : Bool) : Scope :=
  if ownedOrControlled then .direct
  else if acquiredConsumedEnergy then .purchasedEnergy else .otherIndirect

/-- Gross inventory, separate biogenic CO₂, and base-year change evidence. -/
structure Inventory where
  scope1 : Nat
  scope2 : Nat
  scope3 : Nat
  biogenicCO2 : Nat
  relevance : Bool
  completeness : Bool
  consistency : Bool
  transparency : Bool
  accuracy : Bool
  scopesSeparatelyReported : Bool
  exclusionsJustified : Bool
  significantStructuralOrMethodChange : Bool
  baseYearRecalculated : Bool
  deriving Repr

/-- Selected reporting obligations; no reduction-target achievement requirement is invented. -/
def SelectedRequirements (i : Inventory) : Prop :=
  i.relevance = true ∧ i.completeness = true ∧ i.consistency = true ∧
  i.transparency = true ∧ i.accuracy = true ∧ i.scopesSeparatelyReported = true ∧
  i.exclusionsJustified = true ∧
  (i.significantStructuralOrMethodChange = true → i.baseYearRecalculated = true)

/-- Combined mandatory Scope 1 and Scope 2 quantities, without subtracting trades or offsets. -/
def scope12 (i : Inventory) : Nat := i.scope1 + i.scope2

/-- Adding nonnegative Scope 2 emissions cannot decrease Scope 1. -/
theorem scope1_le_scope12 (i : Inventory) : i.scope1 ≤ scope12 i := by
  exact Nat.le_add_right _ _

/-- A controlled facility contributes its full emissions under operational control. -/
theorem operational_full (f : Facility) (h : f.operationalControl = true) :
    attributed .operationalControl f = f.grossTCO2e := by simp [attributed, h]

/-- Illustrative 25% ownership of a facility emitting 120 tonnes. -/
def sampleFacility : Facility := ⟨120, 2500, false, true⟩

/-- Illustrative attribution differs by consolidation policy. -/
def sampleCheck : Bool :=
  attributed .equityShare sampleFacility == 30 &&
  attributed .operationalControl sampleFacility == 120

example : sampleCheck = true := by decide

end GlobalESGLean.Standards.GHGProtocol.Corporate

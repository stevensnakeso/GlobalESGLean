namespace GlobalESGLean.Units

/-- Distinct measurement dimensions prevent accidental addition/comparison across units. -/
structure Mass where
  value : Nat
  deriving DecidableEq, Repr
structure Currency where
  amount : Nat
  code : String
  deriving DecidableEq, Repr
structure Area where
  value : Nat
  unit : String
  deriving DecidableEq, Repr
structure Energy where
  value : Nat
  unit : String
  deriving DecidableEq, Repr
structure Duration where
  value : Nat
  unit : String
  deriving DecidableEq, Repr

/-- Explicit scale factors; callers choose the base unit represented. -/
structure ScaleFactor where
  numerator : Nat
  denominator : Nat
  label : String
  deriving DecidableEq, Repr

def tonne : ScaleFactor := ⟨1000, 1, "kg per tonne"⟩
def million : ScaleFactor := ⟨1000000, 1, "units per million"⟩

/-- Decimal reporting metadata. Error bound is stored in the same integer
    subunits as the scaled value; no implicit rounding policy is assumed. -/
structure DecimalMetric where
  scaledValue : Int
  decimalPlaces : Nat
  rounding : String
  roundingStage : String
  errorBoundScaled : Nat
  deriving DecidableEq, Repr

example : tonne.numerator = 1000 := by decide
example : DecimalMetric.errorBoundScaled
    { scaledValue := 1667, decimalPlaces := 2, rounding := "nearest",
      roundingStage := "after division", errorBoundScaled := 1 } = 1 := by decide

end GlobalESGLean.Units

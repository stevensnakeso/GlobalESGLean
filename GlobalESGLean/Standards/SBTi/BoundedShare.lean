namespace GlobalESGLean.Standards.SBTi

/-- A fraction/share represented in basis points, bounded to 0–100%. This type
    does not model rates of change or absolute net-negative emissions. -/
structure BoundedShare where
  basisPoints : Nat
  within100Pct : basisPoints ≤ 10000
  deriving DecidableEq, Repr

def boundedShare (bp : Nat) : Option BoundedShare :=
  if h : bp ≤ 10000 then some ⟨bp, h⟩ else none

example : (boundedShare 10000).isSome = true := by decide
example : boundedShare 10001 = none := by decide

end GlobalESGLean.Standards.SBTi

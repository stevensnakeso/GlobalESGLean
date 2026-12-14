namespace GlobalESGLean

/-- The three top-level dimensions used to classify ESG guidance. -/
inductive Dimension where
  | environmental
  | social
  | governance
  deriving DecidableEq, Repr

/-- A jurisdiction identified by a stable human-readable name. -/
structure Jurisdiction where
  name : String
  deriving Repr

/-- A minimal, provenance-carrying representation of an ESG guideline. -/
structure Guideline where
  jurisdiction : Jurisdiction
  dimension : Dimension
  identifier : String
  source : String
  statement : String
  deriving Repr

/-- A guideline belongs to the jurisdiction recorded in its metadata. -/
def appliesTo (g : Guideline) (j : Jurisdiction) : Prop :=
  g.jurisdiction = j

 theorem appliesTo_refl (g : Guideline) : appliesTo g g.jurisdiction := by
  rfl

end GlobalESGLean

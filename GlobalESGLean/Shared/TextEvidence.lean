import GlobalESGLean.Basic

namespace GlobalESGLean.Shared

/-- Boundary whitespace shared by source review, reporting standards, and transport inputs.
The range mirrors DocumentStatus's common ASCII + Unicode set: U+0009–000D, space,
U+0085, U+00A0, U+1680, U+2000–200A, U+2028–2029, U+202F, U+205F, U+3000, BOM.
This is a deliberately explicit finite predicate, not a claim about every Unicode space. -/
def isEvidenceWhitespace (c : Char) : Bool :=
  let n := c.toNat
  n == 0x20 || (n >= 0x09 && n <= 0x0D) || n == 0x85 || n == 0xA0 ||
    n == 0x1680 || (n >= 0x2000 && n <= 0x200A) || n == 0x2028 ||
    n == 0x2029 || n == 0x202F || n == 0x205F || n == 0x3000 || n == 0xFEFF

/-- True exactly when a string contains at least one non-whitespace character. -/
def hasEvidenceContent (s : String) : Bool := s.data.any (fun c => !isEvidenceWhitespace c)

example : hasEvidenceContent " " = false := by decide
example : hasEvidenceContent "  　 ﻿" = false := by decide
example : hasEvidenceContent "valid" = true := by decide

end GlobalESGLean.Shared

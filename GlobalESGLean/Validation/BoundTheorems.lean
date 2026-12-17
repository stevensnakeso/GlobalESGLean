import GlobalESGLean.Standards.GHGProtocol.Corporate
import GlobalESGLean.Standards.GRI.ClimateChange2025
import GlobalESGLean.Standards.SBTi.Validation

/-! Audited bounds for externally reported values. Appendix A/B proofs from task 5;
    their dependencies are printed individually in AxiomAudit. -/
namespace GlobalESGLean.Validation.BoundTheorems

open GlobalESGLean.Standards.GHGProtocol.Corporate
/-- A verified reported equity attribution cannot exceed the facility's gross emissions. -/
theorem reported_equity_bound {f : Facility} {n : Nat}
    (h : verifiedEquityAttribution f = some n) : n ≤ f.grossTCO2e := by
  unfold verifiedEquityAttribution at h
  split at h
  · rename_i hv
    have hm := Nat.mul_le_mul_left f.grossTCO2e hv
    simp [attributed] at h
    omega
  · contradiction

open GlobalESGLean.Standards.GRI.ClimateChange2025
/-- Verified GRI expenditure share in basis points is at most 10000. -/
theorem reported_plan_bound {p : Plan} {n : Nat}
    (h : verifiedExpenditureBasisPoints p = some n) : n ≤ 10000 := by
  unfold verifiedExpenditureBasisPoints at h
  split at h
  · rename_i valid
    simp only [Bool.and_eq_true, decide_eq_true_eq] at valid
    have hle : p.expenditure ≤ p.totalExpenditure := by
      repeat' first | exact valid | replace valid := valid.1
    unfold expenditureBasisPoints at h
    split at h
    · contradiction
    · have hm := Nat.mul_le_mul_right 10000 hle
      have hd : 0 < p.totalExpenditure := by omega
      rw [← Option.some.inj h]
      apply Nat.le_of_lt_succ
      apply (Nat.div_lt_iff_lt_mul hd).2
      omega
  · contradiction

open GlobalESGLean.Standards.SBTi
/-- A fully qualified SBTi pair cannot provide near-term coverage above 10000 bp. -/
theorem qualified_near_coverage_bounded (i : ValidationInput)
    (h : pairQualified (validatePair i) = true) :
    i.nearTarget.coverageBp ≤ 10000 := by
  unfold pairQualified at h
  simp only [Bool.and_eq_true] at h
  have hall := List.all_eq_true.mp h.2
  cases hs : i.scope3Share with
  | invalid raw =>
    have bad := hall ("C4Trigger", CheckResult.fail
      s!"C4 input error: scope 3 share {raw} bp exceeds 10000; trigger cannot be inferred")
      (by simp [validatePair, Id.run, hs])
    simp [checkStatusAllowed] at bad
  | valid share =>
    by_cases hover : i.nearTarget.coverageBp > 10000
    · have bad := hall ("C6Coverage", CheckResult.fail
        "C6 input error: provided near-term scope 3 coverage exceeds 10000 bp")
        (by simp [validatePair, Id.run, hs, hover])
      simp [checkStatusAllowed] at bad
    · omega

/-! C6 ≥ 6700 proof attempt/obstruction: the current model stores C6 as a
`CheckResult`, whose `.pass _` payload is an arbitrary message, and `pairQualified`
checks only that status via `checkStatusAllowed`; that function accepts every
`.pass _` without connecting the status to `nearTermScope3CoverageSatisfied`.
Consequently qualification alone does not imply the numerical C6 predicate. A
sound theorem requires tightening `pairQualified`/`checkStatusAllowed` to encode
that relationship; this task keeps the scope additive rather than altering that
core acceptance semantics. The below-trigger + no-exception case correctly has
`.notApplicable`, so must not acquire a lower-bound obligation. -/
end GlobalESGLean.Validation.BoundTheorems

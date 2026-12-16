import crates.signal.proofs.property_4.Binding
open Lampe
namespace RLN.Signal

/-- Q1.1 completeness. Given an ideal assignment, both casts are exact,
the comparison succeeds and the generated helper can run on any heap. -/
theorem comparison {H : Digests} {a : Inputs} {o} (ok : Ideal H a o) :
    (a.id.val : U 32).toNat = a.id.val ∧ (a.limit.val : U 32).toNat = a.limit.val ∧
    (a.id.val : U 32) < (a.limit.val : U 32) ∧
    Total env («signal-0.0.0::utils::less_than».call h![] h![a.id,a.limit]) := by
  obtain ⟨i,l,cmp⟩ := exactCasts ok.1 ok.2.1
  exact ⟨i,l,cmp,less _ _ cmp⟩
end RLN.Signal

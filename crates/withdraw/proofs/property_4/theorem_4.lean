import crates.withdraw.proofs.property_3.theorem_3
open Lampe
namespace RLN.Withdraw

/-- Q1.1 completeness. Every valid assignment can pass its recipient field
unchanged to the generated call, which returns some commitment. -/
theorem addressInput {H : Arr 1 → F} {s a c : F} (ok : Ideal H s a c) :
    ∃ t, t = a ∧ t.val < 2^160 ∧ ∃ out, R s t out :=
  ⟨a,rfl,ok.1,accepts s a⟩
end RLN.Withdraw

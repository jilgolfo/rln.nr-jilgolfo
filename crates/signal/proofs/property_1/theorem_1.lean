import crates.signal.proofs.property_1.Assignments
open Lampe
namespace RLN.Signal

/-- Original counter order, soundness refutation at assignment scope.
The supplied ID is 2^32. Its low word is zero, so the guard succeeds with limit one.
The generated call supplies the public return. Lean checks the input arithmetic
and applies the successful execution proof with the same ABI arguments. -/
theorem counterOrder :
    let a := sample 1 4294967296
    (∃ o, R a o) ∧ ¬ a.id.val < a.limit.val ∧ a.limit.val < 2^32 ∧ Binary a := by
  dsimp only
  exact ⟨accepts _ (by decide), by decide, by decide, by unfold Binary; decide⟩
end RLN.Signal

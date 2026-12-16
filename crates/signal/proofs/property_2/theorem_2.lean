import crates.signal.proofs.property_1.Assignments
open Lampe
namespace RLN.Signal

/-- Original limit width, soundness refutation at assignment scope.
The supplied limit is 2^32 + 1 and the ID is zero. The low word of the limit is one.
The generated call supplies the public return. Lean checks the input arithmetic
and applies the successful execution proof with the same ABI arguments. -/
theorem limitWidth :
    let a := sample 4294967297 0
    (∃ o, R a o) ∧ ¬ a.limit.val < 2^32 ∧ a.id.val < a.limit.val ∧ Binary a := by
  dsimp only
  exact ⟨accepts _ (by decide), by decide, by decide, by unfold Binary; decide⟩
end RLN.Signal

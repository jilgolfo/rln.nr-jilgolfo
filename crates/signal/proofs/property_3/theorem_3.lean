import crates.signal.proofs.property_1.Assignments
open Lampe
namespace RLN.Signal

/-- Path direction, soundness refutation at assignment scope.
Each direction is two. Comparing with one yields false, which is a valid selector.
The generated call supplies the public return. Lean checks the input arithmetic
and applies the successful execution proof with the same ABI arguments. -/
theorem direction :
    let a := sample 1 0 2
    (∃ o, R a o) ∧ ¬ Binary a ∧ a.id.val < a.limit.val ∧ a.limit.val < 2^32 := by
  dsimp only
  exact ⟨accepts _ (by decide), by intro h; exact (by decide : ¬ ((sample 1 0 2).dirs.get (0 : Fin 16) = 0 ∨ (sample 1 0 2).dirs.get (0 : Fin 16) = 1)) (h 0), by decide, by decide⟩
end RLN.Signal

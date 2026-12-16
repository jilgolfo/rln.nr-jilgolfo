import crates.signal.proofs.property_4.Binding
open Lampe
namespace RLN.Signal

/-- Q2.1 completeness. For an ideal path, the selector computed by
equality to one and the Boolean casts is the original direction.
The generated path helper succeeds for every leaf with these arrays. -/
theorem selectors {H : Digests} {a : Inputs} {o} (ok : Ideal H a o) :
    (∀ i : Fin 16, (if a.dirs.get i = 1 then 1 else 0 : U 32).toNat =
      (a.dirs.get i).val) ∧
    ∀ x : F, Total env («signal-0.0.0::utils::compute_merkle_root».call h![]
      h![x,a.dirs,a.siblings]) := by
  refine ⟨?_,fun x => merkle x _ _⟩
  intro i
  rcases ok.2.2.1 i with h | h <;> rw [h] <;> decide
end RLN.Signal

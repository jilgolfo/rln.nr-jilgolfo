import crates.withdraw.proofs.property_2.Lookup
open Lampe
namespace RLN.Withdraw

/-- P2.1, soundness. For every secret s, public address a and assigned
commitment c, acceptance implies c = H₁(s) independently of a.
Invert the unique entry, its argument array and the library call, using
the one-input hash contract for the field function in §3.2. -/
theorem commitment (H : Arr 1 → F) (hash : Contract1 env H)
    (s a c : F) (run : R s a c) : c = H (one s) := by
  apply conclude (P := fun x => x = H (one s)) _ run
  apply openCall _ uniqueMain
  apply chain
  apply obsFn
  apply chain
  refine obsmkArray rfl ?_
  refine hashStep (hash _ _) ?_
  exact fun _ _ => rfl
end RLN.Withdraw

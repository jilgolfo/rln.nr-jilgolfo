import crates.withdraw.proofs.property_4.theorem_4
import crates.withdraw.proofs.property_5.theorem_5
open Lampe
namespace RLN.Withdraw

/-- Q-shared.1 completeness. Keep the assigned secret, address and return.
Supply the address from Q1 and realize the exact digest from Q2. -/
theorem complete (H : Arr 1 → F) (hash : Contract1 env H)
    (s a c : F) (ok : Ideal H s a c) : R s a c := by
  obtain ⟨t,rfl,_,_⟩ := addressInput ok
  rw [ok.2]
  exact compute H hash _ _
end RLN.Withdraw

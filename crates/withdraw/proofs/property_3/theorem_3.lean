import crates.withdraw.proofs.property_1.theorem_1
import crates.withdraw.proofs.property_2.theorem_2
open Lampe
namespace RLN.Withdraw

def Ideal (H : Arr 1 → F) (s a c : F) := a.val < 2^160 ∧ c = H (one s)

/-- P-shared.1 soundness fails under decision D2 for every hash H.
The generated call can return on a field outside the 160-bit domain. -/
theorem unsound (H : Arr 1 → F) : ¬ ∀ s a c, R s a c → Ideal H s a c := by
  intro sound
  obtain ⟨⟨o,run⟩,bad⟩ := recipient
  exact bad (sound _ _ o run).1

/-- With the library contract, the full remaining guarantee is the
registered commitment for every public recipient field. -/
theorem surviving (H : Arr 1 → F) (hash : Contract1 env H) :
    ∀ s a c, R s a c → c = H (one s) :=
  commitment H hash
end RLN.Withdraw

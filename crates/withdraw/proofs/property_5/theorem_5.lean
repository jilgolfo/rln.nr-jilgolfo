import crates.withdraw.proofs.property_3.theorem_3
open Lampe
namespace RLN.Withdraw

/-- Q2.1 completeness. For every address a, the generated execution
returns the one-input digest of s under the primitive contract.
Identify the existential result by inverting the same call. -/
theorem compute (H : Arr 1 → F) (hash : Contract1 env H) (s a : F) :
    R s a (H (one s)) := by
  obtain ⟨o,run⟩ := accepts s a
  exact commitment H hash s a o run ▸ run
end RLN.Withdraw

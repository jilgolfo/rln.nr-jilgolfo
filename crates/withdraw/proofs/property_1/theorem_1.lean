import crates.withdraw.proofs.property_1.Assignments
open Lampe
namespace RLN.Withdraw

/-- Recipient width, soundness refutation at assignment scope.
The field representing 2^160 lies just outside the canonical address range of decision D2.
The generated call supplies the public return. Lean checks the input arithmetic
and applies the successful execution proof with the same ABI arguments. -/
theorem recipient :
    (∃ o, R 0 (1461501637330902918203684832716283019655932542976) o) ∧ ¬ (1461501637330902918203684832716283019655932542976 : Fp p).val < 2^160 :=
  ⟨accepts _ _, by decide⟩
end RLN.Withdraw

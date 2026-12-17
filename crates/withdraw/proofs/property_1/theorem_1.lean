import crates.withdraw.proofs.Examples
namespace RLN.Withdraw

/-- Soundness refutation. The address may exceed the 160-bit encoding.
Here x is the public assignment including the return and w is the supplied private
assignment. The checked execution and the offending original value contradict
the universal implication below. -/
theorem property_1 : ¬ ∀ x w, R x w → x.1.val < 2^160 := by
  intro h
  exact wideCheck.2.1 (h _ _ wideAccepted)
end RLN.Withdraw

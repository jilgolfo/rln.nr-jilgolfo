import crates.withdraw.proofs.Examples
namespace RLN.Withdraw

/-- Soundness refutation. The accepted address violates the ideal conjunction.
Here x is the public assignment including the return and w is the supplied private
assignment. The checked execution and the offending original value contradict
the universal implication below. -/
theorem property_3 : ¬ ∀ x w, R x w → S x w := by
  intro h
  exact wideCheck.2.1 (h _ _ wideAccepted).1
end RLN.Withdraw

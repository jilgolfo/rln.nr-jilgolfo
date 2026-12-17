import crates.signal.proofs.Examples
namespace RLN.Signal

/-- Soundness refutation. The accepted counter violates the ideal conjunction.
Here x is the public assignment including the return and w is the supplied private
assignment. The checked execution and the offending original value contradict
the universal implication below. -/
theorem property_6 : ¬ ∀ x w, R x w → S x w := by
  intro h
  exact largeCheck.2.1 (h _ _ largeAccepted).1
end RLN.Signal

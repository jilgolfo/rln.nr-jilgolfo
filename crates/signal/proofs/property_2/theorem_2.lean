import crates.signal.proofs.Examples
namespace RLN.Signal

/-- Soundness refutation. The original direction at level zero may be two.
Here x is the public assignment including the return and w is the supplied private
assignment. The checked execution and the offending original value contradict
the universal implication below. -/
theorem property_2 : ¬ ∀ x w, R x w → binary w := by
  intro h
  exact nonbitCheck.2.2.1 (h _ _ nonbitAccepted)
end RLN.Signal

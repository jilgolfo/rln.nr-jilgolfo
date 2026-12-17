import crates.signal.proofs.Examples
namespace RLN.Signal

/-- Soundness refutation. A message ID may exceed the original limit, and the limit can exceed 32 bits.
Here x is the public assignment including the return and w is the supplied private
assignment. The checked execution and the offending original value contradict
the universal implication below. -/
theorem property_1 : ¬ ∀ x w, R x w → bound w := by
  intro h
  exact largeCheck.2.1 (h _ _ largeAccepted)
theorem limitTooWide : ¬ ∀ x w, R x w → w.limit.val < 2^32 := by
  intro h
  exact Nat.not_lt_of_ge highCheck.2.2.1 (h _ _ highAccepted)
end RLN.Signal

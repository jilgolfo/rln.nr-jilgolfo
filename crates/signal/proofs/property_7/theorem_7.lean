import crates.signal.proofs.property_1.theorem_1
import crates.signal.proofs.property_4.Residual
open Lampe
namespace RLN.Signal

/-- P-shared.1 soundness fails for every choice of reference hashes H.
The counter-order witness contradicts the first ideal conjunct. -/
theorem unsound (H : Digests) : ¬ ∀ a o, R a o → Ideal H a o := by
  intro sound
  obtain ⟨⟨o,run⟩,bad,_⟩ := counterOrder
  exact bad (sound _ o run).1

/-- Under the primitive contracts, retain the exact three outputs, positive
limit and original order for a representable ID. The root uses the direction
rule in ordering, with all non-one directions selecting the left order. -/
theorem surviving {H : Digests} (hash : Contracts env H) {a : Inputs} {o}
    (run : R a o) :
    0 < a.limit.val ∧ (a.id.val < 2^32 → a.id.val < a.limit.val) ∧
    o = expected H a :=
  ⟨(residual hash run).1, (residual hash run).2, (observed hash run).2⟩
end RLN.Signal

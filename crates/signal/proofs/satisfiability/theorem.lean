import crates.signal.proofs.satisfiability.Candidate
namespace RLN.Signal

/-- signal ∃ x ∈ X, w ∈ W. R(x,w)

The public x contains the signal coordinate, external nullifier and returned y,
root and nullifier. The private w supplies the secret, limit, message ID, 16
siblings and 16 direction fields. No assignments were fixed. R applies
«signal-0.0.0::main».call with no generics in «signal-0.0.0».env over BN254,
from the empty state, requiring success with that output for every allocation.
The final state is internal. [The candidate](Candidate.lean) comes from an
original Noir run. Lean checked it using the verified execution rules. -/
theorem satisfiable : ∃ (x : X) (w : W), R x w :=
  ⟨publicValues,witness,checked⟩
end RLN.Signal

import crates.withdraw.proofs.satisfiability.Candidate
namespace RLN.Withdraw

/-- withdraw ∃ x ∈ X, w ∈ W. R(x,w)

The public x contains the address and returned commitment. The private w is
the secret. No assignments were fixed. R applies «withdraw-0.0.0::main».call
to the secret and address with no generics in «withdraw-0.0.0».env over BN254.
Execution starts with an empty state and must succeed with that commitment
for every allocation. The final state is internal. [The candidate](Candidate.lean)
comes from an original Noir run. Lean checked it using the verified execution rules. -/
theorem satisfiable : ∃ (x : X) (w : W), R x w :=
  ⟨publicValues,witness,checked⟩
end RLN.Withdraw

import crates.signal.proofs.Retained
open Lampe
namespace RLN.Signal

/-- Q5.1 completeness for nullifier. For every public x and private w,
$`S(x,w)\Rightarrow`$ $`\exists t,\;n=H_1(a(t))`$.
The proof uses the stated Poseidon contract and the checked entry or fold rules. -/
theorem property_11 (h : Hashes (env false)) (x : X) (w : W) (hs : S x w) :
    x.nullifier = H1 (slope x w) ∧ R x w :=
  ⟨hs.2.2.2.2,complete h x w hs⟩
end RLN.Signal

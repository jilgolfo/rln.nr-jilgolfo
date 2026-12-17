import crates.signal.proofs.Retained
open Lampe
namespace RLN.Signal

/-- Q-shared.1 completeness for composition. For every public x and private w,
$`S(x,w)\Rightarrow`$ $`R(x,w)`$.
The proof uses the stated Poseidon contract and the checked entry or fold rules. -/
theorem property_12 (h : Hashes (env false)) (x : X) (w : W) (hs : S x w) :
    R x w :=
  complete h x w hs
end RLN.Signal

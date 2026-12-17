import crates.withdraw.proofs.Binding
open Lampe
namespace RLN.Withdraw

/-- Q-shared.1 completeness for composition. For every public x and private w,
$`S(x,w)\Rightarrow`$ $`R(x,w)`$.
The proof uses the stated Poseidon contract and the checked entry or fold rules. -/
theorem property_6 (h : Unary (env true)) (x : X) (w : W) (hs : S x w) :
    R x w :=
  (characterization h x w).mpr hs.2
end RLN.Withdraw

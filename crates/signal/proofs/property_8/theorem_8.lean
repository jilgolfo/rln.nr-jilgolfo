import crates.signal.proofs.Retained
open Lampe
namespace RLN.Signal

/-- Q2.1 completeness for binary path. For every public x and private w,
$`S(x,w)\Rightarrow`$ $`\exists t,\;\forall i\lt16,\ j_i(t)=[d_i]\land j_i(t)\in\{0,1\}`$.
The local construction follows from the original encoding guard and uses no hash premise. -/
theorem property_8 (x : X) (w : W) (hs : S x w) :
    ∀ i : Fin 16, select (w.directions.get i) = (w.directions.get i).val ∧
      select (w.directions.get i) ∈ ({0,1} : Set Nat) :=
  selectors w hs.2.1
end RLN.Signal

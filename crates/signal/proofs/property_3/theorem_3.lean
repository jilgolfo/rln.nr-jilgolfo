import crates.signal.proofs.Retained
open Lampe
namespace RLN.Signal

/-- P3.1 soundness for rate commitment and root. For every public x and private w,
$`R(x,w)\Rightarrow`$ $`B(d)\Rightarrow r=z_{16}`$.
The proof uses the stated Poseidon contract and the checked entry or fold rules. -/
theorem property_3 (h : Hashes (env false)) (x : X) (w : W) (hr : R x w) :
    binary w → x.root = root w :=
  (retained h x w hr).2.2.1
end RLN.Signal

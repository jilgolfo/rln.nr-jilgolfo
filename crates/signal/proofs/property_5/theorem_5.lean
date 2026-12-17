import crates.signal.proofs.Retained
open Lampe
namespace RLN.Signal

/-- P5.1 soundness for nullifier. For every public x and private w,
$`R(x,w)\Rightarrow`$ $`n=H_1(H_3(s,e,m))`$.
The proof uses the stated Poseidon contract and the checked entry or fold rules. -/
theorem property_5 (h : Hashes (env false)) (x : X) (w : W) (hr : R x w) :
    x.nullifier = tag x w :=
  (retained h x w hr).2.2.2.2
end RLN.Signal

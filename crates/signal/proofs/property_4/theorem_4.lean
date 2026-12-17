import crates.signal.proofs.Retained
open Lampe
namespace RLN.Signal

/-- P4.1 soundness for share. For every public x and private w,
$`R(x,w)\Rightarrow`$ $`y=s+H_3(s,e,m)u`$.
The proof uses the stated Poseidon contract and the checked entry or fold rules. -/
theorem property_4 (h : Hashes (env false)) (x : X) (w : W) (hr : R x w) :
    x.y = share x w :=
  (retained h x w hr).2.2.2.1
end RLN.Signal

import crates.withdraw.proofs.Binding
open Lampe
namespace RLN.Withdraw

/-- P2.1 soundness for identity commitment. For every public x and private w,
$`R(x,w)\Rightarrow`$ $`C=H_1(s)`$.
The proof uses the stated Poseidon contract and the checked entry or fold rules. -/
theorem property_2 (h : Unary (env true)) (x : X) (w : W) (hr : R x w) :
    x.2 = H1 w ∧ ∀ a : F, R (a,x.2) w :=
  ⟨(characterization h x w).mp hr,fun a => substitute x w a hr⟩
end RLN.Withdraw

import crates.withdraw.proofs.Binding
open Lampe
namespace RLN.Withdraw

/-- Q2.1 completeness for identity commitment. For every public x and private w,
$`S(x,w)\Rightarrow`$ $`\exists t,\;C(t)=H_1(s)=C`$.
The proof uses the stated Poseidon contract and the checked entry or fold rules. -/
theorem property_5 (h : Unary (env true)) (x : X) (w : W) (hs : S x w) :
    x.2 = H1 w ∧ ∀ a : F, a.val < 2^160 → R (a,x.2) w :=
  ⟨hs.2,fun a _ => (characterization h (a,x.2) w).mpr hs.2⟩
end RLN.Withdraw

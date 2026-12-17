import crates.withdraw.proofs.Binding
open Lampe
namespace RLN.Withdraw

/-- Q1.1 completeness for recipient encoding. For every public x and private w,
$`S(x,w)\Rightarrow`$ $`\exists t,\;A(t)=A\land [A]\lt2^{160}`$.
The local construction follows from the original encoding guard and uses no hash premise. -/
theorem property_4 (x : X) (w : W) (hs : S x w) :
    ∃ a : F, a = x.1 ∧ a.val < 2^160 :=
  ⟨x.1,rfl,hs.1⟩
end RLN.Withdraw

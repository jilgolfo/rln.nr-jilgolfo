import crates.signal.proofs.Retained
open Lampe
namespace RLN.Signal

/-- Q4.1 completeness for share. For every public x and private w,
$`S(x,w)\Rightarrow`$ $`\exists t,\;a(t)=H_3(s,e,m)\land y=s+a(t)u`$.
The proof uses the stated Poseidon contract and the checked entry or fold rules. -/
theorem property_10 (h : Hashes (env false)) (x : X) (w : W) (hs : S x w) :
    ∃ a : F, a = H3 w.secret x.externalNullifier w.messageId ∧ x.y = w.secret + a*x.coord ∧ R x w :=
  ⟨slope x w,rfl,hs.2.2.2.1,complete h x w hs⟩
end RLN.Signal

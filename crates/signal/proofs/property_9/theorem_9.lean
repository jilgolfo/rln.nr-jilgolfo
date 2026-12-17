import crates.signal.proofs.Retained
open Lampe
namespace RLN.Signal

/-- Q3.1 completeness for rate commitment and root. For every public x and private w,
$`S(x,w)\Rightarrow`$ $`\exists t,\;z_0(t)=H_2(H_1(s),L)\land (\forall i\lt16,\ z_{i+1}(t)=M(z_i(t),b_i,j_i(t)))\land z_{16}(t)=r`$.
The proof uses the stated Poseidon contract and the checked entry or fold rules. -/
theorem property_9 (h : Hashes (env false)) (x : X) (w : W) (hs : S x w) :
    Returns (env false) («signal-0.0.0::utils::compute_merkle_root».call (lp := P)
      h![] h![leaf w,w.directions,w.siblings]) x.root ∧ R x w :=
  by
  have eq := (hs.2.2.1 hs.2.1).trans (agree w hs.2.1).symm
  exact ⟨(iffReturn (foldSteps h (leaf w) w.directions w.siblings) x.root).mpr
    ⟨trivial,eq⟩,complete h x w hs⟩
end RLN.Signal

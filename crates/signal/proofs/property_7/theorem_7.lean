import crates.signal.proofs.Retained
open Lampe
namespace RLN.Signal

/-- Q1.1 completeness for counter range. For every public x and private w,
$`S(x,w)\Rightarrow`$ $`\exists t,\;[m]_{32}=[m]\land [L]_{32}=[L]\land [m]_{32}\lt [L]_{32}`$.
The local construction follows from the original encoding guard and uses no hash premise. -/
theorem property_7 (x : X) (w : W) (hs : S x w) :
    (low w.messageId).toNat = w.messageId.val ∧ (low w.limit).toNat = w.limit.val ∧
    allowed w.messageId w.limit ∧ Returns (env false)
      («signal-0.0.0::utils::less_than».call (lp := P) h![] h![w.messageId,w.limit]) () :=
  by
  obtain ⟨a,b,c⟩ := exactWords w hs.1
  exact ⟨a,b,c,(iffReturn (lesser w.messageId w.limit) ()).mpr ⟨c,rfl⟩⟩
end RLN.Signal

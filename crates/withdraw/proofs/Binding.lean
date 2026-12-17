import shared_proof_support.Hashes
open Lampe
namespace RLN.Withdraw

/-- The arithmetic relation permits substitution of any address at fixed secret
and commitment. This makes no statement about modifying a proof transcript. -/
theorem substitute (x : X) (w a : F) (hr : R x w) : R (a,x.2) w := by
  obtain ⟨_,_,hb⟩ := callInv «withdraw-0.0.0::main» uniqueMain h![] h![w,x.1] hr
  unfold R Returns
  exact Omni.callDecl («fn» := «withdraw-0.0.0::main».fn) rfl mem_withdraw rfl rfl rfl hb
end RLN.Withdraw

import crates.signal.proofs.satisfiability.Signal
open Lampe
namespace RLN.Signal

/-- signal ∃ x ∈ X, w ∈ W. R(x,w)

The public vector contains the signal field, external nullifier and returned
(y, root, nullifier). The witness contains the secret, limit, message ID,
16 siblings and 16 direction fields, in that order. No assignment was fixed.
The generated main call has no generics and starts with an empty heap on BN254.
For every allocation choice the final state is internal and the result is successful.
We chose zero inputs except for a limit of one. Lean checks the guard, every hash
and the entire path, and supplies the public output from that execution. -/
theorem satisfiable :
    ∃ (x ext : Fp p) (out : V («signal-0.0.0::Output».tp h![]))
      (secret lim id : Fp p) (siblings dirs : Arr 16),
      Omni p «signal-0.0.0».env ∅
        («signal-0.0.0::main».call h![] h![secret,lim,id,siblings,dirs,x,ext])
        (fun r => ∃ z, r = some (z,out)) := by
  let zeros : Arr 16 := List.Vector.replicate 16 0
  obtain ⟨out,_,run⟩ := result (succeeds 0 1 0 zeros zeros 0 0 (by decide))
  exact ⟨0,0,out,0,1,0,zeros,zeros,run ∅⟩

end RLN.Signal

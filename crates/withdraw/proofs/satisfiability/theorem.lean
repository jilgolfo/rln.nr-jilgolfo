import crates.withdraw.proofs.satisfiability.Withdraw
open Lampe
namespace RLN.Withdraw

/-- withdraw ∃ x ∈ X, w ∈ W. R(x,w)

The public vector contains the address and the returned commitment. The witness
is the private identity secret. No assignment was fixed. The generated main
call takes secret then address with no generics and an empty initial heap on BN254.
For every allocation choice the final state is internal and the result is successful.
We chose zero for both inputs. Lean checks the generated one-input hash and
supplies the public commitment from that execution. -/
theorem satisfiable :
    ∃ address commitment secret : Fp p,
      Omni p «withdraw-0.0.0».env ∅
        («withdraw-0.0.0::main».call h![] h![secret,address])
        (fun r => ∃ z, r = some (z,commitment)) := by
  obtain ⟨out,_,run⟩ := result (succeeds 0 0)
  exact ⟨0,out,0,run ∅⟩

end RLN.Withdraw

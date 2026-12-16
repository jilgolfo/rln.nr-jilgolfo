import crates.withdraw.proofs.satisfiability.Withdraw
open Lampe
namespace RLN.Withdraw

def R (s address out : Fp p) :=
  Omni p env ∅ («withdraw-0.0.0::main».call h![] h![s,address])
    (fun r => ∃ z, r = some (z,out))

theorem accepts (s address : Fp p) : ∃ o, R s address o := by
  obtain ⟨o,_,run⟩ := result (succeeds s address)
  exact ⟨o,run ∅⟩

theorem honest : (∃ o, R 0 0 o) ∧ (0 : Fp p).val < 2^160 :=
  ⟨accepts 0 0, by decide⟩
end RLN.Withdraw

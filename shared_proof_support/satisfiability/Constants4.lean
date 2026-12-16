import shared_proof_support.satisfiability.Constants3
open Lampe
namespace RLN
set_option maxHeartbeats 0
set_option maxRecDepth 65536
set_option pp.deepTerms false


theorem config4 {Γ} (lib : Core Γ)
    (c : Arr 88) (m d : Mat 4) (s : Arr 392) :
    Total Γ («poseidon-0.0.0::poseidon::config».call h![4,88,392]
      h![4,8,56,5,c,m,d,s]) (Good 4 88 392 56) := by
  apply enter _ lib.config
  repeat' first
    | execStep
    | decide
    | exact ⟨c,m,d,s,rfl⟩

theorem constants4 {Γ} (lib : Core Γ)
    (mem : «poseidon-0.0.0::poseidon::bn254::consts::x5_4_config» ∈ Γ.functions)
    (ma : «poseidon-0.0.0::poseidon::bn254::consts::alpha» ∈ Γ.functions) :
    Total Γ («poseidon-0.0.0::poseidon::bn254::consts::x5_4_config».call h![] h![])
      (Good 4 88 392 56) := by
  apply enter _ mem
  repeat execStep
  refine invoke (exponent ma) ?_
  rintro _ rfl
  repeat first | execStep | refine arrayStep rfl ?_
  refine invoke (config4 lib _ _ _ _) ?_
  exact fun _ h => h
end RLN

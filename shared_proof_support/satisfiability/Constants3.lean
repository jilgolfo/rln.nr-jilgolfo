import shared_proof_support.satisfiability.Constants2
open Lampe
namespace RLN
set_option maxHeartbeats 0
set_option maxRecDepth 65536
set_option pp.deepTerms false


theorem config3 {Γ} (lib : Core Γ)
    (c : Arr 81) (m d : Mat 3) (s : Arr 285) :
    Total Γ («poseidon-0.0.0::poseidon::config».call h![3,81,285]
      h![3,8,57,5,c,m,d,s]) (Good 3 81 285 57) := by
  apply enter _ lib.config
  repeat' first
    | execStep
    | decide
    | exact ⟨c,m,d,s,rfl⟩

theorem constants3 {Γ} (lib : Core Γ)
    (mem : «poseidon-0.0.0::poseidon::bn254::consts::x5_3_config» ∈ Γ.functions)
    (ma : «poseidon-0.0.0::poseidon::bn254::consts::alpha» ∈ Γ.functions) :
    Total Γ («poseidon-0.0.0::poseidon::bn254::consts::x5_3_config».call h![] h![])
      (Good 3 81 285 57) := by
  apply enter _ mem
  repeat execStep
  refine invoke (exponent ma) ?_
  rintro _ rfl
  repeat first | execStep | refine arrayStep rfl ?_
  refine invoke (config3 lib _ _ _ _) ?_
  exact fun _ h => h
end RLN

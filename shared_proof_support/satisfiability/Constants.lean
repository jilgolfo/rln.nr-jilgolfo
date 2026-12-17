import shared_proof_support.satisfiability.Permutation
set_option maxRecDepth 16384
set_option maxHeartbeats 16000000
set_option linter.unusedVariables false
open Lampe
namespace RLN

theorem mem_x5_2_config (w : Bool) : «poseidon-0.0.0::poseidon::bn254::consts::x5_2_config» ∈ (env w).functions := by
  cases w <;> find_decl

def go_x5_2_config (w : Bool) (c : Ctx) :
    Plan (env w) c («poseidon-0.0.0::poseidon::PoseidonConfig».tp h![2,72,168]) := by
  assemble «poseidon-0.0.0::poseidon::bn254::consts::x5_2_config» with mem_x5_2_config using h![] on h![]

theorem mem_x5_3_config (w : Bool) : «poseidon-0.0.0::poseidon::bn254::consts::x5_3_config» ∈ (env w).functions := by
  cases w <;> find_decl

def go_x5_3_config (w : Bool) (c : Ctx) :
    Plan (env w) c («poseidon-0.0.0::poseidon::PoseidonConfig».tp h![3,81,285]) := by
  assemble «poseidon-0.0.0::poseidon::bn254::consts::x5_3_config» with mem_x5_3_config using h![] on h![]

theorem mem_x5_4_config (w : Bool) : «poseidon-0.0.0::poseidon::bn254::consts::x5_4_config» ∈ (env w).functions := by
  cases w <;> find_decl

def go_x5_4_config (w : Bool) (c : Ctx) :
    Plan (env w) c («poseidon-0.0.0::poseidon::PoseidonConfig».tp h![4,88,392]) := by
  assemble «poseidon-0.0.0::poseidon::bn254::consts::x5_4_config» with mem_x5_4_config using h![] on h![]

end RLN

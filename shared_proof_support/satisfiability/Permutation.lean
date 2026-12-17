import shared_proof_support.satisfiability.Rounds
set_option maxRecDepth 16384
set_option maxHeartbeats 16000000
set_option linter.unusedVariables false
open Lampe
namespace RLN

theorem mem_permute (w : Bool) : «poseidon-0.0.0::poseidon::permute» ∈ (env w).functions := by
  cases w <;> find_decl

def go_permute (w : Bool) (c : Ctx) (T : U 32) (N : U 32) (X : U 32) (v0 : D («poseidon-0.0.0::poseidon::PoseidonConfig».tp h![T,N,X])) (v1 : D (.array .field T)) :
    Plan (env w) c (.array .field T) := by
  assemble «poseidon-0.0.0::poseidon::permute» with mem_permute using h![T,N,X] on h![v0,v1]

end RLN

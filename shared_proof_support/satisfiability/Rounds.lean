import shared_proof_support.satisfiability.Compile
set_option maxRecDepth 16384
set_option maxHeartbeats 16000000
set_option linter.unusedVariables false
open Lampe
namespace RLN

theorem mem_to_le_bits (w : Bool) : «std-1.0.0-beta.14::field::to_le_bits» ∈ (env w).functions := by
  cases w <;> find_decl

def go_to_le_bits (w : Bool) (c : Ctx) (N : U 32) (v0 : D (.field)) :
    Plan (env w) c (.array (.u 1) N) := by
  assemble «std-1.0.0-beta.14::field::to_le_bits» with mem_to_le_bits using h![N] on h![v0]

theorem mem_pow_32 (w : Bool) : «std-1.0.0-beta.14::field::pow_32» ∈ (env w).functions := by
  cases w <;> find_decl

def go_pow_32 (w : Bool) (c : Ctx) (v0 : D (.field)) (v1 : D (.field)) :
    Plan (env w) c (.field) := by
  assemble «std-1.0.0-beta.14::field::pow_32» with mem_pow_32 using h![] on h![v0,v1]

theorem mem_sigma (w : Bool) : «poseidon-0.0.0::poseidon::sigma» ∈ (env w).functions := by
  cases w <;> find_decl

def go_sigma (w : Bool) (c : Ctx) (N : U 32) (v0 : D (.array .field N)) :
    Plan (env w) c (.array .field N) := by
  assemble «poseidon-0.0.0::poseidon::sigma» with mem_sigma using h![N] on h![v0]

theorem mem_apply_matrix (w : Bool) : «poseidon-0.0.0::poseidon::apply_matrix» ∈ (env w).functions := by
  cases w <;> find_decl

def go_apply_matrix (w : Bool) (c : Ctx) (N : U 32) (v0 : D (.array (.array .field N) N)) (v1 : D (.array .field N)) :
    Plan (env w) c (.array .field N) := by
  assemble «poseidon-0.0.0::poseidon::apply_matrix» with mem_apply_matrix using h![N] on h![v0,v1]

theorem mem_config (w : Bool) : «poseidon-0.0.0::poseidon::config» ∈ (env w).functions := by
  cases w <;> find_decl

def go_config (w : Bool) (c : Ctx) (T : U 32) (N : U 32) (X : U 32) (v0 : D (.field)) (v1 : D (.u 8)) (v2 : D (.u 8)) (v3 : D (.field)) (v4 : D (.array .field N)) (v5 : D (.array (.array .field T) T)) (v6 : D (.array (.array .field T) T)) (v7 : D (.array .field X)) :
    Plan (env w) c («poseidon-0.0.0::poseidon::PoseidonConfig».tp h![T,N,X]) := by
  assemble «poseidon-0.0.0::poseidon::config» with mem_config using h![T,N,X] on h![v0,v1,v2,v3,v4,v5,v6,v7]

theorem mem_alpha (w : Bool) : «poseidon-0.0.0::poseidon::bn254::consts::alpha» ∈ (env w).functions := by
  cases w <;> find_decl

def go_alpha (w : Bool) (c : Ctx) :
    Plan (env w) c (.field) := by
  assemble «poseidon-0.0.0::poseidon::bn254::consts::alpha» with mem_alpha using h![] on h![]

end RLN

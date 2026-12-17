import shared_proof_support.satisfiability.Constants
set_option maxRecDepth 16384
set_option maxHeartbeats 16000000
set_option linter.unusedVariables false
open Lampe
namespace RLN

theorem mem_x5_2 (w : Bool) : «poseidon-0.0.0::poseidon::bn254::perm::x5_2» ∈ (env w).functions := by
  cases w <;> find_decl

def go_x5_2 (w : Bool) (c : Ctx) (v0 : D (.array .field 2)) :
    Plan (env w) c (.array .field 2) := by
  assemble «poseidon-0.0.0::poseidon::bn254::perm::x5_2» with mem_x5_2 using h![] on h![v0]

theorem mem_hash_1 (w : Bool) : «poseidon-0.0.0::poseidon::bn254::hash_1» ∈ (env w).functions := by
  cases w <;> find_decl

def go_hash_1 (w : Bool) (c : Ctx) (v0 : D (.array .field 1)) :
    Plan (env w) c (.field) := by
  assemble «poseidon-0.0.0::poseidon::bn254::hash_1» with mem_hash_1 using h![] on h![v0]

theorem mem_x5_3 (w : Bool) : «poseidon-0.0.0::poseidon::bn254::perm::x5_3» ∈ (env w).functions := by
  cases w <;> find_decl

def go_x5_3 (w : Bool) (c : Ctx) (v0 : D (.array .field 3)) :
    Plan (env w) c (.array .field 3) := by
  assemble «poseidon-0.0.0::poseidon::bn254::perm::x5_3» with mem_x5_3 using h![] on h![v0]

theorem mem_hash_2 (w : Bool) : «poseidon-0.0.0::poseidon::bn254::hash_2» ∈ (env w).functions := by
  cases w <;> find_decl

def go_hash_2 (w : Bool) (c : Ctx) (v0 : D (.array .field 2)) :
    Plan (env w) c (.field) := by
  assemble «poseidon-0.0.0::poseidon::bn254::hash_2» with mem_hash_2 using h![] on h![v0]

theorem mem_x5_4 (w : Bool) : «poseidon-0.0.0::poseidon::bn254::perm::x5_4» ∈ (env w).functions := by
  cases w <;> find_decl

def go_x5_4 (w : Bool) (c : Ctx) (v0 : D (.array .field 4)) :
    Plan (env w) c (.array .field 4) := by
  assemble «poseidon-0.0.0::poseidon::bn254::perm::x5_4» with mem_x5_4 using h![] on h![v0]

theorem mem_hash_3 (w : Bool) : «poseidon-0.0.0::poseidon::bn254::hash_3» ∈ (env w).functions := by
  cases w <;> find_decl

def go_hash_3 (w : Bool) (c : Ctx) (v0 : D (.array .field 3)) :
    Plan (env w) c (.field) := by
  assemble «poseidon-0.0.0::poseidon::bn254::hash_3» with mem_hash_3 using h![] on h![v0]

theorem mem_withdraw : «withdraw-0.0.0::main» ∈ (env true).functions := by
  find_decl

def go_withdraw (c : Ctx) (v0 : D (.field)) (v1 : D (.field)) :
    Plan (env true) c (.field) := by
  assemble «withdraw-0.0.0::main» with mem_withdraw using h![] on h![v0,v1]

theorem mem_less_than : «signal-0.0.0::utils::less_than» ∈ (env false).functions := by
  find_decl

def go_less_than (c : Ctx) (v0 : D (.field)) (v1 : D (.field)) :
    Plan (env false) c (.unit) := by
  assemble «signal-0.0.0::utils::less_than» with mem_less_than using h![] on h![v0,v1]

theorem mem_compute_merkle_root : «signal-0.0.0::utils::compute_merkle_root» ∈ (env false).functions := by
  find_decl

def go_compute_merkle_root (c : Ctx) (v0 : D (.field)) (v1 : D (.array .field 16)) (v2 : D (.array .field 16)) :
    Plan (env false) c (.field) := by
  assemble «signal-0.0.0::utils::compute_merkle_root» with mem_compute_merkle_root using h![] on h![v0,v1,v2]

theorem mem_signal : «signal-0.0.0::main» ∈ (env false).functions := by
  find_decl

def go_signal (c : Ctx) (v0 : D (.field)) (v1 : D (.field)) (v2 : D (.field)) (v3 : D (.array .field 16)) (v4 : D (.array .field 16)) (v5 : D (.field)) (v6 : D (.field)) :
    Plan (env false) c («signal-0.0.0::Output».tp h![]) := by
  assemble «signal-0.0.0::main» with mem_signal using h![] on h![v0,v1,v2,v3,v4,v5,v6]

end RLN

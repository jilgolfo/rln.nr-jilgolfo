import shared_proof_support.satisfiability.Rules
import «poseidon-0.0.0».Extracted.Poseidon.Mod
open Lampe
namespace RLN
set_option maxHeartbeats 1000000
abbrev Arr (n : U 32) := V (.array .field n)

theorem sigma {Γ} (mem : «poseidon-0.0.0::poseidon::sigma» ∈ Γ.functions)
    (n : U 32) (a : Arr n) :
    Total Γ («poseidon-0.0.0::poseidon::sigma».call h![n] h![a]) := by
  apply enter _ mem
  execute
  all_goals simp only [Builtin.CastTp.cast, BitVec.zeroExtend_eq_setWidth, BitVec.setWidth_eq,
    BitVec.lt_def] at * <;> assumption

theorem matrix {Γ} (mem : «poseidon-0.0.0::poseidon::apply_matrix» ∈ Γ.functions)
    (n : U 32) (m : V (.array (.array .field n) n)) (a : Arr n) :
    Total Γ («poseidon-0.0.0::poseidon::apply_matrix».call h![n] h![m,a]) := by
  apply enter _ mem
  execute
  all_goals simp only [Builtin.CastTp.cast, BitVec.zeroExtend_eq_setWidth, BitVec.setWidth_eq,
    BitVec.lt_def] at * <;> assumption

end RLN

import shared_proof_support.satisfiability.Hashes
import «signal-0.0.0».Extracted
open Lampe
namespace RLN.Signal
set_option maxHeartbeats 4000000
set_option maxRecDepth 8192
abbrev env := «signal-0.0.0».env
theorem library : Library env :=
  included (fun _ h => List.mem_append_left _ (List.mem_append_right _ h))

theorem less (id lim : Fp p) (ok : (id.val : U 32) < (lim.val : U 32)) :
    Total env («signal-0.0.0::utils::less_than».call h![] h![id,lim]) := by
  apply enter _ (List.mem_append_left _ (List.mem_append_left _
    (List.mem_append_right _ (.tail _ (.head _)))))
  repeat execStep
  · exact decide_eq_true ok
  · execute

theorem merkle (leaf : Fp p) (dirs siblings : Arr 16) :
    Total env («signal-0.0.0::utils::compute_merkle_root».call h![] h![leaf,dirs,siblings]) := by
  apply enter _ (List.mem_append_left _ (List.mem_append_left _
    (List.mem_append_right _ (.head _))))
  repeat' first
    | execStep
    | refine arrayStep rfl ?_
    | apply iterateAll
    | refine invoke (hash2 library _) ?_
    | exact True.intro
    | (intro)
  all_goals
    rename_i i lo hi v
    try exact hi
  all_goals
    simp only [Builtin.CastTp.cast]
    split <;> decide

theorem succeeds (secret lim id : Fp p) (siblings dirs : Arr 16) (x ext : Fp p)
    (ok : (id.val : U 32) < (lim.val : U 32)) :
    Total env («signal-0.0.0::main».call h![] h![secret,lim,id,siblings,dirs,x,ext]) := by
  apply enter _ (List.mem_append_left _ (List.mem_append_left _
    (List.mem_append_left _ (.tail _ (.head _)))))
  repeat' first
    | execStep
    | refine arrayStep rfl ?_
    | refine invoke (hash1 library _) ?_
    | refine invoke (hash2 library _) ?_
    | refine invoke (hash3 library _) ?_
    | refine invoke (merkle _ _ _) ?_
    | refine invoke (less id lim ok) ?_
    | exact True.intro
    | (intro)
end RLN.Signal

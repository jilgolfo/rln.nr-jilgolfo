import shared_proof_support.satisfiability.Hashes
import «withdraw-0.0.0».Extracted
open Lampe
namespace RLN.Withdraw
abbrev env := «withdraw-0.0.0».env
theorem library : Library env :=
  included (fun _ h => List.mem_append_left _ (List.mem_append_right _ h))

theorem succeeds (secret address : Fp p) :
    Total env («withdraw-0.0.0::main».call h![] h![secret,address]) := by
  apply enter _ (List.mem_append_left _ (List.mem_append_left _ (.head _)))
  repeat' first
    | execStep
    | refine arrayStep rfl ?_
    | refine invoke (hash1 library _) ?_
    | exact True.intro
    | (intro)
end RLN.Withdraw

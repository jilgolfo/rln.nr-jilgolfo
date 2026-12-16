import crates.signal.proofs.satisfiability.Signal
open Lampe
namespace RLN.Signal

abbrev Output := V («signal-0.0.0::Output».tp h![])
structure Inputs where
  secret : Fp p
  limit : Fp p
  id : Fp p
  siblings : Arr 16
  dirs : Arr 16
  x : Fp p
  ext : Fp p

def R (a : Inputs) (out : Output) :=
  Omni p env ∅ («signal-0.0.0::main».call h![]
    h![a.secret,a.limit,a.id,a.siblings,a.dirs,a.x,a.ext])
    (fun r => ∃ z, r = some (z,out))

def Binary (a : Inputs) :=
  ∀ i : Fin 16, a.dirs.get i = 0 ∨ a.dirs.get i = 1

def sample (lim id : Fp p) (b : Fp p := 0) : Inputs :=
  ⟨0,lim,id,List.Vector.replicate 16 0,List.Vector.replicate 16 b,0,0⟩

theorem accepts (a : Inputs) (ok : (a.id.val : U 32) < (a.limit.val : U 32)) :
    ∃ o, R a o := by
  obtain ⟨o,_,run⟩ := result (succeeds _ _ _ a.siblings a.dirs a.x a.ext ok)
  exact ⟨o,run ∅⟩

theorem honest : (∃ o, R (sample 1 0) o) ∧ (sample 1 0).id.val < (sample 1 0).limit.val ∧
    (sample 1 0).limit.val < 2^32 ∧ Binary (sample 1 0) :=
  ⟨accepts _ (by decide), by decide, by decide, by unfold Binary; decide⟩
end RLN.Signal

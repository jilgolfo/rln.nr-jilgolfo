import crates.signal.proofs.property_1.Inversion
import shared_proof_support.Contracts
open Lampe
namespace RLN.Signal
set_option maxHeartbeats 3000000
set_option maxRecDepth 8192

def path (H : Digests) (dirs siblings : Arr 16) (leaf : F) : Nat → F
  | 0 => leaf
  | n+1 =>
    let v := path H dirs siblings leaf n
    if h : n < 16 then
      let i : Fin 16 := ⟨n,h⟩
      let y := siblings.get i
      H.h₂ (if dirs.get i = 1 then two y v else two v y)
    else v

theorem loop16 {s : S} {lo : U 32} {body : U 32 → E .unit}
    {k : S → Unit → Prop} (I : Nat → S → Prop)
    (bound : lo.toNat ≤ 16) (init : I lo.toNat s)
    (step : ∀ i : U 32, i.toNat < 16 → ∀ z, I i.toNat z →
      Ensures env z (body i) (fun z' _ => I (i.toNat+1) z'))
    (finish : ∀ z, I 16 z → k z ()) :
    Ensures env s (.loop lo 16 body) k := by
  intro Q run
  cases run with
  | loopDone h hr =>
    change 16 ≤ lo.toNat at h
    exact .inr ⟨s,(),finish s (by rwa [Nat.le_antisymm h bound]),hr⟩
  | loopNext h hr =>
    change lo.toNat < 16 at h
    have next : (lo+1).toNat = lo.toNat+1 := by
      rw [BitVec.toNat_add]
      exact Nat.mod_eq_of_lt (show lo.toNat + 1 < 2 ^ 32 by omega)
    have go : Ensures env s (.letIn (body lo) (fun _ => .loop (lo+1) 16 body)) k := by
      apply chain
      apply strengthen (step lo h s init)
      intro z _ hz
      exact loop16 I (by rw [next]; omega) (by rwa [next]) step finish
    exact go Q hr
termination_by 16 - lo.toNat
decreasing_by omega

theorem rootValue {H : Digests} (hash : Contracts env H)
    {s : S} {leaf : F} {dirs siblings : Arr 16} {k : S → F → Prop}
    (h : ∀ z, k z (path H dirs siblings leaf 16)) :
    Ensures env s («signal-0.0.0::utils::compute_merkle_root».call h![] h![leaf,dirs,siblings]) k := by
  apply openCall _ uniqueRoot
  apply chain
  apply obsLen
  apply chain
  apply obsRef
  intro addr
  apply chain
  apply obsU
  apply chain
  apply loop16 (fun i z => z.vals.lookup addr = some ⟨.field,path H dirs siblings leaf i⟩)
  · decide
  · simp [State.insertVal]; rfl
  · intro i hi z hz
    apply chain
    apply obsCast
    apply chain
    apply obsarrayIndex
    intro hd
    apply chain
    apply obsField
    apply chain
    apply obsfEq
    apply chain
    apply obsCast
    apply chain
    apply obsRead hz
    apply chain
    apply obsCast
    apply chain
    apply obsarrayIndex
    intro hs
    apply chain
    refine obsmkArray rfl ?_
    apply chain
    apply obsCast
    apply chain
    apply obsCast
    apply chain
    apply obsarrayIndex
    intro hleft
    apply chain
    apply obsU
    apply chain
    apply obsCast
    apply chain
    apply obsuSub
    intro hsub
    apply chain
    apply obsCast
    apply chain
    apply obsarrayIndex
    intro hright
    apply chain
    apply obsmakeData
    apply chain
    apply obsgetMember
    apply chain
    apply obsgetMember
    apply chain
    apply obsFn
    apply chain
    refine obsmkArray rfl ?_
    apply chain
    refine hashStep (hash.pair _ _) ?_
    intro z' fr
    apply chain
    apply obsWrite (fr addr (by simp) _ hz)
    apply obsSkip
    simp only [State.insertVal, Finmap.lookup_insert]
    rw [path, dif_pos hi]
    dsimp only
    split <;> rename_i eq
    · have hsel : decide (dirs.get ⟨(Builtin.CastTp.cast (p := p) (tp := .u 32)
          (tp' := .u 32) i).toNat,hd⟩ = ((1 : Int) : F)) = true := decide_eq_true eq
      simp only [hsel] at *
      rfl
    · have hsel : decide (dirs.get ⟨(Builtin.CastTp.cast (p := p) (tp := .u 32)
          (tp' := .u 32) i).toNat,hd⟩ = ((1 : Int) : F)) = false := decide_eq_false eq
      simp only [hsel] at *
      rfl
  · intro z hz
    apply obsRead hz
    exact h _
end RLN.Signal

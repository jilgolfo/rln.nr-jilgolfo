import crates.signal.proofs.property_4.Path
open Lampe
namespace RLN.Signal
set_option maxHeartbeats 3000000
set_option maxRecDepth 8192

def slope (H : Digests) (a : Inputs) := H.h₃ (three a.secret a.ext a.id)
def leaf (H : Digests) (a : Inputs) := H.h₂ (two (H.h₁ (one a.secret)) a.limit)
def root (H : Digests) (a : Inputs) := path H a.dirs a.siblings (leaf H a) 16
def expected (H : Digests) (a : Inputs) : Output :=
  (a.secret + slope H a * a.x, root H a, H.h₁ (one (slope H a)), ())
def Ideal (H : Digests) (a : Inputs) (out : Output) :=
  a.id.val < a.limit.val ∧ a.limit.val < 2^32 ∧ Binary a ∧ out = expected H a

theorem observed {H : Digests} (hash : Contracts env H)
    {a : Inputs} {out} (run : R a out) :
    (a.id.val : U 32) < (a.limit.val : U 32) ∧ out = expected H a := by
  apply conclude (P := fun o => (a.id.val : U 32) < (a.limit.val : U 32) ∧ o = expected H a) _ run
  apply openCall _ uniqueMain
  apply chain
  apply obsFn
  apply chain
  refine obsmkArray rfl ?_
  apply chain
  refine hashStep (hash.single _ _) ?_
  intro z2 _
  apply chain
  apply obsFn
  apply chain
  refine obsmkArray rfl ?_
  apply chain
  refine hashStep (hash.pair _ _) ?_
  intro z5 _
  apply chain
  apply obsFn
  apply chain
  apply rootValue hash
  intro z
  apply chain
  apply obsFn
  apply chain
  apply orderGuard
  intro guard
  apply chain
  apply obsFn
  apply chain
  refine obsmkArray rfl ?_
  apply chain
  refine hashStep (hash.triple _ _) ?_
  intro z12 _
  apply chain
  apply obsfMul
  apply chain
  apply obsfAdd
  apply chain
  apply obsFn
  apply chain
  refine obsmkArray rfl ?_
  apply chain
  refine hashStep (hash.single _ _) ?_
  intro z17 _
  apply obsmakeData
  exact ⟨guard,rfl⟩

theorem exactCasts {a : Inputs} (ord : a.id.val < a.limit.val) (lim : a.limit.val < 2^32) :
    (a.id.val : U 32).toNat = a.id.val ∧ (a.limit.val : U 32).toNat = a.limit.val ∧
    (a.id.val : U 32) < (a.limit.val : U 32) := by
  have i : (a.id.val : U 32).toNat = a.id.val := Nat.mod_eq_of_lt (ord.trans lim)
  have l : (a.limit.val : U 32).toNat = a.limit.val := Nat.mod_eq_of_lt lim
  exact ⟨i,l,by rw [BitVec.lt_def,i,l]; exact ord⟩

theorem canonical {H : Digests} (hash : Contracts env H)
    {a : Inputs} (ord : a.id.val < a.limit.val) (lim : a.limit.val < 2^32) :
    R a (expected H a) := by
  obtain ⟨o,run⟩ := accepts a (exactCasts ord lim).2.2
  exact (observed hash run).2 ▸ run
end RLN.Signal

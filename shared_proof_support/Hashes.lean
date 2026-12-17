import shared_proof_support.Contracts
open Lampe
namespace RLN
set_option maxHeartbeats 2000000
set_option maxRecDepth 4096
abbrev one (s : F) : D (.array .field 1) := ⟨[s],rfl⟩
abbrev two (s t : F) : D (.array .field 2) := ⟨[s,t],rfl⟩
abbrev three (s t u : F) : D (.array .field 3) := ⟨[s,t,u],rfl⟩

/-- Two-sided contract for the extracted one-input primitive, independent of the entry. -/
def Unary (g : Env) := ∀ s : F, Steps g
  («poseidon-0.0.0::poseidon::bn254::hash_1».call (lp := P) h![] h![one s]) Any Any (H1 s)

structure Hashes (g : Env) : Prop where
  unary : Unary g
  pair : ∀ s t : F, Steps g
    («poseidon-0.0.0::poseidon::bn254::hash_2».call (lp := P) h![] h![two s t]) Any Any (H2 s t)
  framed : ∀ (a : Address) (v s t : F), Steps g
    («poseidon-0.0.0::poseidon::bn254::hash_2».call (lp := P) h![] h![two s t])
      (Cell a v) (Cell a v) (H2 s t)
  triple : ∀ s e m : F, Steps g
    («poseidon-0.0.0::poseidon::bn254::hash_3».call (lp := P) h![] h![three s e m]) Any Any (H3 s e m)

theorem iffReturn {t g e v G} (h : Steps g (t := t) e Any Any v G) (r : D t) :
    Returns g e r ↔ G ∧ r = v := by
  constructor
  · intro run
    obtain ⟨hg,_,_,_,he⟩ := h.must (s := ∅) trivial run (by rintro ⟨_,eq⟩; cases eq)
    cases he
    exact ⟨hg,rfl⟩
  · rintro ⟨hg,rfl⟩
    exact (h.can (s := ∅) trivial hg).consequence fun _ ⟨f,eq,_⟩ => ⟨f,eq⟩

namespace Withdraw
theorem uniqueMain : Unique (env true) «withdraw-0.0.0::main» :=
  memUnique (mem_withdraw) (by native_decide)

theorem mainSteps (h : Unary (env true)) (w a : F) :
    Steps (env true) («withdraw-0.0.0::main».call (lp := P) h![] h![w,a]) Any Any (H1 w) := by
  refine declStep _ mem_withdraw uniqueMain ?_
  refine thenP fnStep ?_
  refine thenP (arrStep (t := .field) (n := 1)) ?_
  exact h w

theorem characterization (h : Unary (env true)) (x : X) (w : W) : R x w ↔ x.2 = H1 w :=
  (iffReturn (mainSteps h w x.1) x.2).trans (by simp; rfl)
end Withdraw

theorem assertStep {g A} {b : Bool} : Steps g (.callBuiltin [.bool] .unit Builtin.assert h![b])
    A A () (b = true) := by
  constructor
  · intro s Q h ho hn
    cases ho with
    | callBuiltin hb =>
      cases hb with
      | ok hp hq => exact ⟨by simpa using hp,s,h,hq⟩
      | err _ bad => exact (hn bad).elim
  · rintro s h rfl
    exact .callBuiltin (Builtin.genericPureOmni.ok (a := ()) (by rfl) ⟨s,rfl,h⟩)

namespace Signal
def low (x : F) : U 32 := BitVec.ofNat 32 x.val
def allowed (m l : F) := low m < low l
theorem uniqueLT : Unique (env false) «signal-0.0.0::utils::less_than» :=
  memUnique mem_less_than (by native_decide)

theorem lesser (m l : F) :
    Steps (env false) («signal-0.0.0::utils::less_than».call (lp := P) h![] h![m,l])
      Any Any () (allowed m l) := by
  refine declStep _ mem_less_than uniqueLT ?_
  refine thenP castStep ?_
  refine thenP castStep ?_
  refine thenP uLtStep ?_
  refine bindBoth assertStep skipStep ?_
  simp only [decide_eq_true_eq,and_true]
  rfl
end Signal
end RLN

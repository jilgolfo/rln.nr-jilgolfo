import crates.signal.proofs.Loop
open Lampe
namespace RLN.Signal
set_option maxHeartbeats 3000000
set_option maxRecDepth 8192

def choose (v b d : F) := if d = 1 then H2 b v else H2 v b
def update (b d : Path16) : Next := fun v i => choose v (b.get i) (d.get i)
def folded (w : W) := (List.finRange 16).foldl (update w.siblings w.directions) (leaf w)

theorem agree (w : W) (h : binary w) : folded w = root w := by
  have eq : update w.siblings w.directions =
      fun (v : F) (i : Fin 16) => parent v (w.siblings.get i) (w.directions.get i) := by
    funext v i
    have both : ∀ (x y z : F), z = 0 ∨ z = 1 → choose x y z = parent x y z := by
      rintro x y z (rfl|rfl) <;> simp [choose,parent]
    exact both _ _ _ (h i)
  unfold folded root
  rw [eq]; rfl

theorem uniqueFold : Unique (env false) «signal-0.0.0::utils::compute_merkle_root» :=
  memUnique mem_compute_merkle_root (by native_decide)

theorem projStep {g A t name ts} {mem : Member t ts} {xs : D (.tuple name ts)} :
    Steps g (Expr.getMember (name := name) xs mem) A A (Builtin.indexTpl xs mem) := by
  exact pureStep (sgn := fun n => ([.tuple n ts],t))
    (desc := fun _ args => ⟨True,fun _ => match args with | h![tpl] => Builtin.indexTpl tpl mem⟩)
    (xs := h![xs]) name (by intro a b h; simp at h; exact h) trivial

theorem changeCell {g a v u} :
    Steps g (Expr.modifyLens (tp₁ := .field) (tp₂ := .field) (ptr a) u .nil)
      (Cell a v) (Cell a u) () := by
  constructor
  · intro s Q h ho _
    have hb := builtinInv ho
    cases hb with
    | ok hl hv hm he hq =>
      unfold Cell at h
      change s.vals.lookup a = some _ at hl
      rw [h] at hl
      cases hl
      cases hv
      cases hm
      subst_vars
      exact ⟨trivial,s.insertVal a ⟨.field,u⟩,Finmap.lookup_insert _,hq⟩
    | err _ _ hm => cases hm
  · intro s h _
    apply Omni.callBuiltin
    apply Builtin.modifyLensOmni.ok (p := P) (st := s.vals) (lens := (Lens.nil : Lens D .field .field)) (ref := ptr a) (v' := u) (hr := rfl) (base_val := v) (s' := u) h rfl rfl rfl
    exact ⟨s.insertVal a ⟨.field,u⟩,rfl,Finmap.lookup_insert _⟩

theorem foldSteps (h : Hashes (env false)) (v : F) (d b : Path16) :
    Steps (env false) («signal-0.0.0::utils::compute_merkle_root».call (lp := P) h![] h![v,d,b])
      Any Any ((List.finRange 16).foldl (update b d) v) := by
  refine declStep _ mem_compute_merkle_root uniqueFold ?_
  refine thenP lenStep ?_
  apply localCell
  intro a
  refine thenP numStep ?_
  refine thenP (loopFold (a := a) (update b d) _ ?_) readCell
  intro j hj z
  refine thenP castStep ?_
  refine thenP (indexStep (t := .field) (n := 16) (i := j) hj) ?_
  refine thenP litStep ?_
  refine thenP fEqStep ?_
  refine thenP castStep ?_
  refine thenP readCell ?_
  refine thenP castStep ?_
  refine thenP (indexStep (t := .field) (n := 16) (i := j) hj) ?_
  refine thenP (arrStep (t := .field) (n := 2)) ?_
  refine thenP castStep ?_
  refine thenP castStep ?_
  unfold update choose
  split
  · rename_i he
    erw [decide_eq_true he]
    refine thenP (indexStep (t := .field) (n := 2) (i := 1) (by decide)) ?_
    refine thenP numStep ?_
    refine thenP castStep ?_
    refine thenP (uSubStep (x := 1) (y := 1) (by decide)) ?_
    refine thenP castStep ?_
    refine thenP (indexStep (t := .field) (n := 2) (i := 0) (by decide)) ?_
    refine thenP dataStep ?_
    refine thenP projStep ?_
    refine thenP projStep ?_
    refine thenP fnStep ?_
    refine thenP (arrStep (t := .field) (n := 2)) ?_
    refine thenP (h.framed a z (b.get ⟨_,hj⟩) z) ?_
    exact thenP changeCell skipStep
  · rename_i he
    erw [decide_eq_false he]
    refine thenP (indexStep (t := .field) (n := 2) (i := 0) (by decide)) ?_
    refine thenP numStep ?_
    refine thenP castStep ?_
    refine thenP (uSubStep (x := 1) (y := 0) (by decide)) ?_
    refine thenP castStep ?_
    refine thenP (indexStep (t := .field) (n := 2) (i := 1) (by decide)) ?_
    refine thenP dataStep ?_
    refine thenP projStep ?_
    refine thenP projStep ?_
    refine thenP fnStep ?_
    refine thenP (arrStep (t := .field) (n := 2)) ?_
    refine thenP (h.framed a z z (b.get ⟨_,hj⟩)) ?_
    exact thenP changeCell skipStep
end RLN.Signal

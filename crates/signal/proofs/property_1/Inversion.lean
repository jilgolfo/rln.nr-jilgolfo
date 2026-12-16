import crates.signal.proofs.property_1.Lookup
import crates.signal.proofs.property_1.Assignments
open Lampe
namespace RLN.Signal
set_option maxHeartbeats 3000000
set_option maxRecDepth 8192
variable {s : S}

theorem orderGuard {id lim : Fp p} {k : S → Unit → Prop}
    (h : (id.val : U 32) < (lim.val : U 32) → k s ()) :
    Ensures env s («signal-0.0.0::utils::less_than».call h![] h![id,lim]) k := by
  apply openCall _ uniqueLess
  apply chain
  apply obsCast
  apply chain
  apply obsCast
  apply chain
  apply obsLt
  apply chain
  apply obsassert
  intro ha
  apply obsSkip
  exact h (of_decide_eq_true ha)

theorem obsRead {a : Address} {v : Fp p} {k : S → Fp p → Prop}
    (hv : s.vals.lookup a = some ⟨.field,v⟩)
    (h : k s v) :
    Ensures env s (.callBuiltin [.ref .field] .field Builtin.readRef
      h![Ref.mk .field a .nil]) k := by
  intro Q run
  cases run with
  | callBuiltin r =>
    change Builtin.readRefOmni .. at r
    cases r with
    | mk hl hr =>
      rw [show s.vals.lookup a = _ from hv] at hl
      cases hl
      exact .inr ⟨s,v,h,hr⟩

theorem obsWrite {a : Address} {v x : Fp p} {k : S → Unit → Prop}
    (hv : s.vals.lookup a = some ⟨.field,v⟩)
    (h : k (s.insertVal a ⟨.field,x⟩) ()) :
    Ensures env s (.callBuiltin [.ref .field,.field] .unit
      (Builtin.modifyLens (rep := V) (tp₁ := .field) .nil)
      h![Ref.mk .field a .nil,x]) k := by
  intro Q run
  cases run with
  | callBuiltin r =>
    unfold Builtin.modifyLens at r
    dsimp only at r
    cases r with
    | ok hl hg hm hb hr =>
      simp only [Lens.modify, Option.some.injEq] at hm
      subst_vars
      exact .inr ⟨_,_,h,hr⟩
    | err hl hg hm => simp [Lens.modify] at hm

theorem obsRef {v : Fp p} {k : S → Ref .field → Prop}
    (h : ∀ a, k (s.insertVal a ⟨.field,v⟩) (.mk .field a .nil)) :
    Ensures env s (.callBuiltin [.field] (.ref .field) Builtin.ref h![v]) k := by
  intro Q run
  cases run with
  | callBuiltin r =>
    unfold Builtin.ref at r
    dsimp only at r
    cases r with
    | mk hr =>
      let a : Address := ⟨s.vals.keys.sup Address.val + 1⟩
      have ha : a ∉ s.vals := by
        intro he
        have hmem : a ∈ s.vals.keys := by simpa using he
        have hi := Finset.le_sup (f := Address.val) hmem
        exact Nat.not_succ_le_self _ hi
      exact .inr ⟨_,_,h a,hr a ha⟩

theorem lengthResult {ats t} {args : HList V ats}
    {Q : Option (ValHeap p × V t) → Prop} {vh : ValHeap p}
    (run : Builtin.arrayLen.omni p vh ats t args Q) (eq : ats = [.array .field 16]) :
    Q none ∨ ∃ e : t = .u 32, Q (some (vh, e.symm ▸ (16 : V (.u 32)))) := by
  unfold Builtin.arrayLen Builtin.newGenericPureBuiltin at run
  dsimp only at run
  cases run with
  | @ok _ _ a args _ _ hr =>
    cases a with
    | vector => cases eq
    | array tp n =>
      simp only [Builtin.arrayLenSgn, List.cons.injEq, Tp.array.injEq] at eq
      rcases eq with ⟨⟨rfl,rfl⟩,_⟩
      cases args with
      | cons x xs =>
        cases xs
        exact .inr ⟨rfl,hr⟩
  | err _ hr => exact .inl hr

theorem obsLen {x : Arr 16} {k : S → U 32 → Prop}
    (h : k s 16) :
    Ensures env s (.callBuiltin [.array .field 16] (.u 32) Builtin.arrayLen h![x]) k := by
  intro Q run
  cases run with
  | callBuiltin r =>
    rcases lengthResult r rfl with bad | ⟨_,hr⟩
    · exact .inl bad
    · exact .inr ⟨s,_,h,hr⟩
end RLN.Signal

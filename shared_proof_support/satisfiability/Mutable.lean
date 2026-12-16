import shared_proof_support.satisfiability.Execution
open Lampe
namespace RLN
variable {Γ : Env} {ts : List Tp} {vs : M ts} {t u : Tp}

theorem branch {b : Bool} {x y : A ts → E t} {k : M ts → V t → Prop}
    (l : b = true → Run Γ vs x k) (r : b = false → Run Γ vs y k) :
    Run Γ vs (fun a => .ite b (x a) (y a)) k := by
  cases b
  · obtain ⟨w,z,h,f⟩ := r rfl
    exact .ok w z h fun a s hs => .iteFalse (f a s hs)
  · obtain ⟨w,z,h,f⟩ := l rfl
    exact .ok w z h fun a s hs => .iteTrue (f a s hs)

theorem iterateInv {vs : M ts} {w} {lo hi : U w} {b : A ts → U w → E t}
    {k : M ts → Unit → Prop} (I : M ts → Prop) (start : I vs)
    (step : ∀ i, lo ≤ i → i < hi → ∀ v, I v →
      Run Γ v (fun a => b a i) (fun v' _ => I v'))
    (finish : ∀ v, I v → k v ()) :
    Run Γ vs (fun a => .loop lo hi (b a)) k := by
  by_cases h : lo < hi
  · have inc : (lo + 1).toNat = lo.toNat + 1 := by
      have := hi.isLt
      rw [BitVec.toNat_add]
      rw [BitVec.lt_def] at h
      have one : (1 : U w).toNat = 1 % 2 ^ w := rfl
      rw [one, Nat.mod_eq_of_lt (a := 1) (by omega), Nat.mod_eq_of_lt (by omega)]
    have le : lo ≤ lo + 1 := by rw [BitVec.le_def, inc]; omega
    obtain ⟨v,x,hv,f⟩ := step lo (by rw [BitVec.le_def]) h vs start
    obtain ⟨y,z,hz,g⟩ := iterateInv (vs := v) (lo := lo + 1) (hi := hi) (b := b) I hv
      (fun i a => step i (by rw [BitVec.le_def] at le a ⊢; omega)) finish
    refine .ok y z hz fun a s hs => .loopNext h (.letIn (f a s hs) ?_ ?_)
    · rintro _ _ ⟨q,he,hq,hf⟩
      cases he
      apply (g a _ hq).consequence
      rintro r ⟨s',rfl,h',fg⟩
      exact ⟨s',rfl,h',fun i hi v hv => fg i hi v (hf i hi v hv)⟩
    · rintro ⟨_,he,_⟩
      cases he
  · exact .ok vs () (finish _ start) fun a s hs =>
      .loopDone (by change hi ≤ lo; rw [BitVec.le_def]; rw [BitVec.lt_def] at h; omega) ⟨s,rfl,hs,fun _ _ _ h => h⟩
termination_by hi.toNat - lo.toNat
decreasing_by rw [BitVec.lt_def] at h; omega

theorem iterateAll {w} {lo hi : U w} {b : A ts → U w → E t}
    {k : M ts → Unit → Prop}
    (step : ∀ i, lo ≤ i → i < hi → ∀ v, Run Γ v (fun a => b a i) (fun _ _ => True))
    (finish : ∀ v, k v ()) :
    Run Γ vs (fun a => .loop lo hi (b a)) k :=
  iterateInv (fun _ => True) trivial (fun i l h v _ => step i l h v) (fun v _ => finish v)

theorem read1 {vs : M (t :: ts)} {k : M (t :: ts) → V t → Prop}
    (h : k vs vs.1) :
    Run Γ vs (fun a => .callBuiltin [.ref t] t Builtin.readRef
      h![Ref.mk t a.1 .nil]) k := by
  refine .ok vs vs.1 h fun a s hs => .callBuiltin ?_
  apply Builtin.readRefOmni.mk (base_val := vs.1) hs.1
  exact ⟨s,rfl,hs,fun _ _ _ h => h⟩

theorem write1 {r : Tp} {vs : M (t :: ts)} {k : M (t :: ts) → Unit → Prop}
    {l : Lens V t r} {x : V r} {y : V t}
    (he : some y = l.modify vs.1 x)
    (h : k (y,vs.2) ()) :
    Run Γ vs (fun a => .callBuiltin [.ref t,r] .unit (Builtin.modifyLens l)
      h![Ref.mk t a.1 .nil,x]) k := by
  refine .ok (y,vs.2) () h fun a s hs => .callBuiltin ?_
  apply Builtin.modifyLensOmni.ok (hr := rfl) (base_val := vs.1) (base_val' := y)
    (s := vs.1) (s' := y) hs.1 rfl he rfl
  refine ⟨s.insertVal a.1 ⟨t,y⟩,rfl,?_,?_⟩
  · refine ⟨by simp [State.insertVal],hs.2.1,hs.2.2.keep ?_⟩
    intro i hi z hz
    have ne' : i ≠ a.1 := by rintro rfl; exact hs.2.1 hi
    exact (Finmap.lookup_insert_of_ne _ ne').trans hz
  · intro i hi z hz
    have ne : i ≠ a.1 := by rintro rfl; apply hi; simp [keys]
    exact (Finmap.lookup_insert_of_ne _ ne).trans hz

theorem set1 {n i : U 32} {vs : M ((.array t n) :: ts)}
    {k : M ((.array t n) :: ts) → Unit → Prop} {x : V t}
    (g : i.toNat < n.toNat)
    (h : k (vs.1.set ⟨i.toNat,g⟩ x,vs.2) ()) :
    Run Γ vs (fun a => .callBuiltin [.ref (.array t n),t] .unit
      (Builtin.modifyLens (rep := V) (.cons .nil (.array (tp := t) (n := n) i)))
      h![Ref.mk (.array t n) a.1 .nil,x]) k := by
  apply write1 (y := vs.1.set ⟨i.toNat,g⟩ x) _ h
  simp [Lens.modify, g]

theorem read2 {vs : M (u :: t :: ts)} {k : M (u :: t :: ts) → V t → Prop}
    (h : k vs vs.2.1) :
    Run Γ vs (fun a => .callBuiltin [.ref t] t Builtin.readRef
      h![Ref.mk t a.2.1 .nil]) k := by
  refine .ok vs vs.2.1 h fun a s hs => .callBuiltin ?_
  apply Builtin.readRefOmni.mk (base_val := vs.2.1) hs.2.2.1
  exact ⟨s,rfl,hs,fun _ _ _ h => h⟩

theorem write2 {r : Tp} {vs : M (u :: t :: ts)} {k : M (u :: t :: ts) → Unit → Prop}
    {l : Lens V t r} {x : V r} {y : V t}
    (he : some y = l.modify vs.2.1 x)
    (h : k (vs.1,y,vs.2.2) ()) :
    Run Γ vs (fun a => .callBuiltin [.ref t,r] .unit (Builtin.modifyLens l)
      h![Ref.mk t a.2.1 .nil,x]) k := by
  refine .ok (vs.1,y,vs.2.2) () h fun a s hs => .callBuiltin ?_
  apply Builtin.modifyLensOmni.ok (hr := rfl) (base_val := vs.2.1) (base_val' := y)
    (s := vs.2.1) (s' := y) hs.2.2.1 rfl he rfl
  refine ⟨s.insertVal a.2.1 ⟨t,y⟩,rfl,?_,?_⟩
  · have ne : a.1 ≠ a.2.1 := fun eq => hs.2.1 (by simp [keys,eq])
    refine ⟨(Finmap.lookup_insert_of_ne _ ne).trans hs.1,hs.2.1,?_⟩
    refine ⟨by simp [State.insertVal],hs.2.2.2.1,hs.2.2.2.2.keep ?_⟩
    intro i hi z hz
    have ne' : i ≠ a.2.1 := by rintro rfl; exact hs.2.2.2.1 hi
    exact (Finmap.lookup_insert_of_ne _ ne').trans hz
  · intro i hi z hz
    have ne : i ≠ a.2.1 := by rintro rfl; apply hi; simp [keys]
    exact (Finmap.lookup_insert_of_ne _ ne).trans hz

theorem set2 {n i : U 32} {vs : M (u :: (.array t n) :: ts)}
    {k : M (u :: (.array t n) :: ts) → Unit → Prop} {x : V t}
    (g : i.toNat < n.toNat)
    (h : k (vs.1,vs.2.1.set ⟨i.toNat,g⟩ x,vs.2.2) ()) :
    Run Γ vs (fun a => .callBuiltin [.ref (.array t n),t] .unit
      (Builtin.modifyLens (rep := V) (.cons .nil (.array (tp := t) (n := n) i)))
      h![Ref.mk (.array t n) a.2.1 .nil,x]) k := by
  apply write2 (y := vs.2.1.set ⟨i.toNat,g⟩ x) _ h
  simp [Lens.modify, g]

end RLN

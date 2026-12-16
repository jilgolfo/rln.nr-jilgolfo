import Lampe

/-! Successful execution with a finite stack of live mutable locals.
A result and updated locals must work for every allocation of the locals and
every initial heap that contains them. Other live values are preserved. -/
open Lampe
namespace RLN
abbrev p := Crypto.Bn254.prime
abbrev V := Tp.denote p
abbrev E := Expr V
abbrev M := Tp.denoteArgs p
abbrev S := State p

@[reducible] def A : List Tp → Type
  | [] => Unit
  | _ :: ts => Address × A ts

def keys : (ts : List Tp) → A ts → List Address
  | [], _ => []
  | _ :: ts, a => a.1 :: keys ts a.2

def Has : (ts : List Tp) → A ts → M ts → S → Prop
  | [], _, _, _ => True
  | t :: ts, a, v, s => s.vals.lookup a.1 = some ⟨t, v.1⟩ ∧
      a.1 ∉ keys ts a.2 ∧ Has ts a.2 v.2 s

def Frame (ks : List Address) (s z : S) :=
  ∀ i, i ∉ ks → ∀ v, s.vals.lookup i = some v → z.vals.lookup i = some v

theorem Has.keep {ts} {a : A ts} {v s z} (h : Has ts a v s)
    (f : ∀ i ∈ keys ts a, ∀ x, s.vals.lookup i = some x → z.vals.lookup i = some x) :
    Has ts a v z := by
  induction ts with
  | nil => trivial
  | cons t ts ih =>
    exact ⟨f _ (.head _) _ h.1, h.2.1, ih h.2.2 (fun i hi => f i (.tail _ hi))⟩

theorem Has.mem {ts} {a : A ts} {v s} (h : Has ts a v s) (i) (hi : i ∈ keys ts a) :
    i ∈ s.vals := by
  induction ts with
  | nil => cases hi
  | cons t ts ih =>
    rw [keys, List.mem_cons] at hi
    rcases hi with rfl | hi
    · exact Finmap.mem_of_lookup_eq_some h.1
    · exact ih h.2.2 hi

def Post {ts t} (a : A ts) (s : S) (vs : M ts) (x : V t)
    (r : Option (S × V t)) :=
  ∃ z, r = some (z,x) ∧ Has ts a vs z ∧ Frame (keys ts a) s z

inductive Run (Γ : Env) {ts : List Tp} (vs : M ts) {t : Tp}
    (e : A ts → E t) (k : M ts → V t → Prop) : Prop where
  | ok (ws : M ts) (x : V t) (next : k ws x)
      (step : ∀ a s, Has ts a vs s → Omni p Γ s (e a) (Post a s ws x))

variable {Γ : Env} {ts : List Tp} {vs : M ts} {t u : Tp}
    {k : M ts → V t → Prop}

theorem bind {e : A ts → E u} {b : A ts → V u → E t}
    (h : Run Γ vs e (fun ws x => Run Γ ws (fun a => b a x) k)) :
    Run Γ vs (fun a => .letIn (e a) (b a)) k := by
  obtain ⟨w,x,⟨y,z,hz,g⟩,f⟩ := h
  refine .ok y z hz fun a s hs => .letIn (f a s hs) ?_ ?_
  · rintro _ _ ⟨s', he,hw,hf⟩
    cases he
    apply (g a _ hw).consequence
    rintro r ⟨q,rfl,hq,fg⟩
    exact ⟨q,rfl,hq,fun i hi v hv => fg i hi v (hf i hi v hv)⟩
  · rintro ⟨_,he,_⟩
    cases he

theorem alloc {x : V u} {b : A ts → Ref u → E t}
    (h : Run Γ (ts := u :: ts) (x,vs)
      (fun a => b a.2 (.mk u a.1 .nil)) (fun w z => k w.2 z)) :
    Run Γ vs (fun a => .letIn (.callBuiltin [u] (.ref u) Builtin.ref h![x]) (b a)) k := by
  obtain ⟨w,y,hy,f⟩ := h
  refine .ok w.2 y hy fun a s hs => .letIn
    (Q₁ := fun r => ∃ i, i ∉ s.vals ∧ r = some (s.insertVal i ⟨u,x⟩, Ref.mk u i .nil)) ?_ ?_ ?_
  · exact .callBuiltin (Builtin.refOmni.mk fun i hi => ⟨i,hi,rfl⟩)
  · rintro _ _ ⟨i,hi,he⟩
    cases he
    have hn : i ∉ keys ts a := fun h => hi (hs.mem i h)
    have hm : Has (u :: ts) (i,a) (x,vs) (s.insertVal i ⟨u,x⟩) := by
      refine ⟨by simp [State.insertVal], hn, hs.keep ?_⟩
      intro j hj v hv
      exact (Finmap.lookup_insert_of_ne _ (show j ≠ i by rintro rfl; contradiction)).trans hv
    apply (f (i,a) _ hm).consequence
    rintro r ⟨q,rfl,hq,hf⟩
    refine ⟨q,rfl,hq.2.2,?_⟩
    intro j hj v hv
    have hne : j ≠ i := by rintro rfl; exact hi (Finmap.mem_of_lookup_eq_some hv)
    exact hf j (by simp [keys,hne,hj]) v ((Finmap.lookup_insert_of_ne _ hne).trans hv)
  · rintro ⟨_,_,he⟩
    cases he

theorem pureStep {x : V t} {e : E t}
    (h : ∀ s, Omni p Γ s e (fun r => r = some (s,x))) (next : k vs x) :
    Run Γ vs (fun _ => e) k :=
  .ok vs x next fun _ s hs => (h s).consequence (by
    rintro _ rfl
    exact ⟨_,rfl,hs,fun _ _ _ h => h⟩)

def Total (Γ : Env) {t} (e : E t) (P : V t → Prop := fun _ => True) :=
  Run Γ (ts := []) () (fun _ => e) (fun _ => P)

theorem invoke {e : E t} {P} (h : Total Γ e P) (next : ∀ x, P x → k vs x) :
    Run Γ vs (fun _ => e) k := by
  obtain ⟨_,x,hx,f⟩ := h
  refine .ok vs x (next x hx) fun a s hs => (f () s trivial).consequence ?_
  rintro r ⟨q,rfl,_,hf⟩
  exact ⟨q,rfl,hs.keep (fun i _ => hf i (by simp [keys])), fun i _ => hf i (by simp [keys])⟩

theorem enter (d : FunctionDecl) (mem : d ∈ Γ.functions)
    {gs : HList Kind.denote d.fn.generics}
    {args : HList V (d.fn.body V gs).argTps} {P}
    (h : Run Γ (ts := []) () (fun _ => (d.fn.body V gs).body args) (fun _ => P)) :
    Total Γ (d.call gs args) P := by
  obtain ⟨w,x,hx,f⟩ := h
  exact .ok w x hx fun a s hs => .callDecl («fn» := d.fn) rfl mem rfl rfl rfl (f a s hs)

theorem result {e : E t} {P} (h : Total Γ e P) :
    ∃ x, P x ∧ ∀ s, Omni p Γ s e (fun r => ∃ z, r = some (z,x)) := by
  obtain ⟨_,x,hx,f⟩ := h
  refine ⟨x,hx,fun s => (f () s trivial).consequence ?_⟩
  rintro _ ⟨z,hr,_⟩
  exact ⟨z,hr⟩
end RLN

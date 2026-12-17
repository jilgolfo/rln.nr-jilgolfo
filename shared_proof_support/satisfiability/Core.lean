import «signal-0.0.0».Extracted
import «withdraw-0.0.0».Extracted
import Lampe.Crypto.Bn254.Prime
open Lampe
namespace RLN
abbrev P := Crypto.Bn254.prime
abbrev D := Tp.denote P
abbrev V := ValHeap P
abbrev St := State P
abbrev E := Expr D

/-- Mutable locals, with concrete references and a separate executable store. -/
structure Ctx where
  R : Type
  S : Type
  owns : R → Address → Prop
  good : R → S → V → Prop
  live : ∀ {r s h a}, good r s h → owns r a → a ∈ h
  preserve : ∀ {r s h} {h' : V}, good r s h →
    (∀ a, owns r a → h'.lookup a = h.lookup a) → good r s h'

def empty : Ctx := ⟨Unit, Unit, fun _ _ => False, fun _ _ _ => True,
  fun _ h => False.elim h, fun _ _ => trivial⟩

def push (c : Ctx) (t : Tp) : Ctx where
  R := Ref t × c.R
  S := D t × c.S
  owns r a := r.1.addr = a ∨ c.owns r.2 a
  good r s h := r.1 = ⟨t,r.1.addr,.nil⟩ ∧ ¬ c.owns r.2 r.1.addr ∧
    h.lookup r.1.addr = some ⟨t,s.1⟩ ∧ c.good r.2 s.2 h
  live := by
    rintro r s h a ⟨_,_,hl,hg⟩ (ha|ha)
    · subst a; exact Finmap.mem_of_lookup_eq_some hl
    · exact c.live hg ha
  preserve := by
    rintro r s h h' ⟨he,hn,hl,hg⟩ eq
    exact ⟨he,hn,(eq _ (.inl rfl)).trans hl,c.preserve hg fun a ha => eq a (.inr ha)⟩

structure Slot (c : Ctx) (t : Tp) where
  ref : c.R → Ref t
  get : c.S → D t
  put : c.S → D t → c.S
  valid : ∀ {r s h}, c.good r s h →
    (ref r = ⟨t,(ref r).addr,.nil⟩) ∧ c.owns r (ref r).addr ∧
    h.lookup (ref r).addr = some ⟨t,get s⟩ ∧
    ∀ v, c.good r (put s v) (h.insert (ref r).addr ⟨t,v⟩)

def top (c : Ctx) (t : Tp) : Slot (push c t) t where
  ref := Prod.fst
  get := Prod.fst
  put s v := (v,s.2)
  valid := by
    rintro r s h ⟨he,hn,hl,hg⟩
    refine ⟨he,Or.inl rfl,hl,fun v => ⟨he,hn,Finmap.lookup_insert _,c.preserve hg ?_⟩⟩
    intro a ha
    apply Finmap.lookup_insert_of_ne
    exact fun e => hn (e ▸ ha)

def older {c t} (u : Tp) (l : Slot c t) : Slot (push c u) t where
  ref r := l.ref r.2
  get s := l.get s.2
  put s v := (s.1,l.put s.2 v)
  valid := by
    rintro r s h ⟨he,hn,hl,hg⟩
    obtain ⟨e,o,f,z⟩ := l.valid hg
    refine ⟨e,Or.inr o,f,fun v => ⟨he,hn,?_,z v⟩⟩
    rw [Finmap.lookup_insert_of_ne]
    · exact hl
    · intro eq; exact hn (eq ▸ o)


def Keeps (c : Ctx) (r : c.R) (h h' : V) :=
  ∀ a, ¬ c.owns r a → a ∈ h → h'.lookup a = h.lookup a

theorem Keeps.trans {c r h m f} (x : Keeps c r h m) (y : Keeps c r m f) : Keeps c r h f := by
  intro a ha hm
  have H := x a ha hm
  have : a ∈ m := by
    obtain ⟨v,hv⟩ := Finmap.mem_iff.mp hm
    exact Finmap.mem_of_lookup_eq_some (H.trans hv)
  exact (y a ha this).trans H

structure Plan (g : Env) (c : Ctx) (t : Tp) where
  src : c.R → E t
  run : c.S → Option (D t × c.S)
  sound : ∀ {r s} {st : St} {v s'}, c.good r s st.vals → run s = some (v,s') →
    Omni P g st (src r) (fun z => ∃ f : St, z = some (f,v) ∧ c.good r s' f.vals ∧ Keeps c r st.vals f.vals)

variable {g : Env} {c : Ctx} {t u : Tp}

theorem Plan.use (a : Plan g c t) {r : c.R} {s s' : c.S} {st : St} {v} {Q}
    (h : c.good r s st.vals) (e : a.run s = some (v,s'))
    (k : ∀ f : St, c.good r s' f.vals → Keeps c r st.vals f.vals → Q (some (f,v))) :
    Omni P g st (a.src r) Q := by
  apply (a.sound h e).consequence
  rintro _ ⟨f,rfl,hf,m⟩
  exact k f hf m

def seqP (x : Plan g c t) (b : D t → Plan g c u) : Plan g c u where
  src r := .letIn (x.src r) fun v => (b v).src r
  run s := (x.run s).bind fun (v,m) => (b v).run m
  sound := by
    intro r s st v s' h eq
    obtain ⟨⟨a,m⟩,hx,hb⟩ := Option.bind_eq_some_iff.mp eq
    apply Omni.letIn (x.sound h hx)
    · rintro w f ⟨_,e,hf,hm⟩
      cases e
      exact (b a).use hf hb fun f' hf' hm' => ⟨f',rfl,hf',hm.trans hm'⟩
    · rintro ⟨_,e,_⟩; cases e

def localP (t : Tp) (x : D t) (b : Plan g (push c t) u) : Plan g c u where
  src r := .letIn (.callBuiltin [t] (.ref t) Builtin.ref h![x]) fun a => b.src (a,r)
  run s := (b.run (x,s)).map fun (v,m) => (v,m.2)
  sound := by
    intro r s st v s' h eq
    obtain ⟨⟨y,z,m⟩,hb,he⟩ := Option.map_eq_some_iff.mp eq
    cases he
    apply Omni.letIn (Q₁ := fun o => ∃ a : Address, a ∉ st.vals ∧
      o = some (st.insertVal a ⟨t,x⟩, (⟨t,a,.nil⟩ : Ref t)))
    · apply Omni.callBuiltin
      exact Builtin.refOmni.mk fun a ha => ⟨a,ha,rfl⟩
    · rintro w f ⟨a,ha,he⟩
      cases he
      have hh : (push c t).good (⟨t,a,.nil⟩,r) (x,s) (st.insertVal a ⟨t,x⟩).vals := by
        refine ⟨rfl,fun ho => ha (c.live h ho),Finmap.lookup_insert _,c.preserve h ?_⟩
        intro j hj
        exact Finmap.lookup_insert_of_ne _ (fun eq => ha (eq ▸ c.live h hj))
      apply b.use hh hb
      intro f hf hm
      refine ⟨f,rfl,hf.2.2.2,?_⟩
      intro j hn hj
      have ne : j ≠ a := fun e => ha (e ▸ hj)
      exact (hm j (fun o => Or.elim o (Ne.symm ne) hn)
        (Finmap.mem_insert.mpr (.inr hj))).trans (Finmap.lookup_insert_of_ne _ ne)
    · rintro ⟨_,_,e⟩; cases e

def readP (l : Slot c t) : Plan g c t where
  src r := .callBuiltin [.ref t] t Builtin.readRef h![l.ref r]
  run s := some (l.get s,s)
  sound := by
    rintro r s st v s' h eq
    cases eq
    obtain ⟨he,_,hl,_⟩ := l.valid h
    apply Omni.callBuiltin
    rw [he]
    exact Builtin.readRefOmni.mk (base_val := l.get s) hl ⟨st,rfl,h,fun _ _ _ => rfl⟩

def modifyP (l : Slot c t) (lens : Lens D t u) (x : D u) : Plan g c .unit where
  src r := .callBuiltin [.ref t,u] .unit (Builtin.modifyLens lens) h![l.ref r,x]
  run s := (lens.modify (l.get s) x).map fun v => ((),l.put s v)
  sound := by
    intro r s st v s' h eq
    obtain ⟨a,hx,he⟩ := Option.map_eq_some_iff.mp eq
    cases he
    obtain ⟨he,ho,hl,hp⟩ := l.valid h
    apply Omni.callBuiltin
    rw [he]
    apply Builtin.modifyLensOmni.ok (hr := rfl) (base_val := l.get s) (s' := a)
      hl rfl hx.symm rfl
    refine ⟨st.insertVal (l.ref r).addr ⟨t,a⟩,rfl,hp _,?_⟩
    intro j hn _
    exact Finmap.lookup_insert_of_ne _ (fun e => hn (e ▸ ho))

def writeP (l : Slot c t) (x : D t) : Plan g c .unit where
  src r := .callBuiltin [.ref t,t] .unit Builtin.writeRef h![l.ref r,x]
  run s := some ((),l.put s x)
  sound := by
    intro r s st v s' h eq
    cases eq
    obtain ⟨he,ho,hl,hp⟩ := l.valid h
    apply Omni.callBuiltin
    rw [he]
    apply Builtin.writeRefOmni.mk (base_val := l.get s) hl
    refine ⟨st.insertVal (l.ref r).addr ⟨t,x⟩,rfl,hp _,?_⟩
    intro j hn _
    exact Finmap.lookup_insert_of_ne _ (fun e => hn (e ▸ ho))

def branchP (cond : Bool) (x y : Plan g c t) : Plan g c t where
  src r := .ite cond (x.src r) (y.src r)
  run := if cond then x.run else y.run
  sound := by
    intro r s st v s' h eq
    cases cond
    · exact .iteFalse (y.sound h eq)
    · exact .iteTrue (x.sound h eq)

def loopRun {n} (hi : U n) (b : U n → Plan g c t) : Nat → U n → c.S → Option (Unit × c.S)
  | 0, _, _ => none
  | fuel+1, i, s => if i < hi then (b i).run s >>= fun x => loopRun hi b fuel (i+1) x.2 else some ((),s)

def loopP {n} (lo hi : U n) (b : U n → Plan g c t) : Plan g c .unit where
  src r := .loop lo hi fun i => (b i).src r
  run := loopRun hi b (hi.toNat+1) lo
  sound := by
    generalize hi.toNat+1 = fuel
    induction fuel generalizing lo with
    | zero => intro r s st v s' h e; cases e
    | succ k ih =>
      intro r s st v s' h e
      rw [loopRun] at e
      split at e
      · rename_i hlt
        obtain ⟨⟨a,m⟩,hx,hb⟩ := Option.bind_eq_some_iff.mp e
        apply Omni.loopNext hlt
        apply Omni.letIn ((b lo).sound h hx)
        · rintro w f ⟨_,e,hf,hm⟩
          cases e
          apply (ih (lo+1) hf hb).consequence
          rintro _ ⟨f',rfl,hf',hm'⟩
          exact ⟨f',rfl,hf',hm.trans hm'⟩
        · rintro ⟨_,eq,_⟩; cases eq
      · rename_i hge
        cases e
        exact Omni.loopDone (by change hi.toNat ≤ lo.toNat; exact Nat.le_of_not_lt hge) ⟨st,rfl,h,fun _ _ _ => rfl⟩
end RLN

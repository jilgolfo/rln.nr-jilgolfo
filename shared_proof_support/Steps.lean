import shared_proof_support.Ideal
open Lampe Lampe.Builtin
namespace RLN
abbrev Inv := St → Prop
def Any : Inv := fun _ => True
def Cell (a : Address) (v : F) : Inv := fun s => s.vals.lookup a = some ⟨.field,v⟩
variable {g : Env} {t u : Tp} {A B C : Inv} {v : D t} {w : D u} {G : Prop}
def final (B : Inv) (v : D t) (z : Option (St × D t)) : Prop :=
  ∃ f : St, z = some (f,v) ∧ B f

structure Steps (g : Env) (e : E t) (A B : Inv) (v : D t) (guard : Prop := True) : Prop where
  must : ∀ {s : St} {Q}, A s → Omni P g s e Q → ¬ Q none → guard ∧ ∃ f : St, B f ∧ Q (some (f,v))
  can : ∀ {s : St}, A s → guard → Omni P g s e (final B v)

theorem bindBoth {e : E t} {b : D t → E u} {L R : Prop}
    (l : Steps g e A B v L) (r : Steps g (b v) B C w R)
    (hg : G ↔ L ∧ R) : Steps g (.letIn e b) A C w G := by
  constructor
  · intro s Q h ho hn
    cases ho with
    | letIn first next bad =>
      obtain ⟨hl,m,hm,hq⟩ := l.must h first (hn ∘ bad)
      obtain ⟨hr,post⟩ := r.must hm (next _ _ hq) hn
      exact ⟨hg.mpr ⟨hl,hr⟩,post⟩
  · intro s h ok
    apply Omni.letIn (l.can h (hg.mp ok).1)
    · rintro a f ⟨_,he,hf⟩
      cases he
      exact r.can hf (hg.mp ok).2
    · rintro ⟨_,e,_⟩; cases e

theorem thenP {e : E t} {b : D t → E u}
    (l : Steps g e A B v) (r : Steps g (b v) B C w G) :
    Steps g (.letIn e b) A C w G :=
  bindBoth l r (by simp)

theorem guardP {e : E t} {b : D t → E u}
    (l : Steps g e A B v G) (r : Steps g (b v) B C w) :
    Steps g (.letIn e b) A C w G :=
  bindBoth l r (by simp)

theorem fnStep {a : List Tp} {f : FuncRef a t} : Steps g (.fn a t f) A A f := by
  constructor
  · intro s Q h ho _; cases ho; exact ⟨trivial,s,h,by assumption⟩
  · intro s h _; exact .fn ⟨s,rfl,h⟩

theorem skipStep : Steps g .skip A A () := by
  constructor
  · intro s Q h ho _; cases ho; exact ⟨trivial,s,h,by assumption⟩
  · intro s h _; exact .skip ⟨s,rfl,h⟩

theorem litStep {n : Int} : Steps g (.litNum .field n) A A (n : F) := by
  constructor
  · intro s Q h ho _; cases ho; exact ⟨trivial,s,h,by assumption⟩
  · intro s h _; exact .litField ⟨s,rfl,h⟩

theorem numStep {n : Int} : Steps g (.litNum (.u 32) n) A A (n : U 32) := by
  constructor
  · intro s Q h ho _; cases ho; exact ⟨trivial,s,h,by assumption⟩
  · intro s h _; exact .litU ⟨s,rfl,h⟩

theorem castStep [CastTp t u] : Steps g (.callBuiltin [t] u Builtin.cast h![v]) A A
    (CastTp.cast v) := by
  constructor
  · intro s Q h ho _
    cases ho with
    | callBuiltin hb =>
      cases hb with
      | ok hq => exact ⟨trivial,s,h,hq⟩
  · intro s h _; exact .callBuiltin (castOmni.ok ⟨s,rfl,h⟩)

theorem pureInv {α : Type} {sgn : α → List Tp × Tp}
    {desc : {p : Prime} → (a : α) → HList (Tp.denote p) (sgn a).1 →
      (h : Prop) × (h → Tp.denote p (sgn a).2)}
    (inj : Function.Injective sgn) {h : V} {a b xs Q}
    (ho : genericPureOmni sgn desc P h a b xs Q) (hn : ¬ Q none) :
    ∀ (i : α), sgn i = (a,b) → ∀ (ys : HList D (sgn i).1), HEq ys xs →
      ∀ (R : Option (V × D (sgn i).2) → Prop), HEq R Q →
        ∃ ok : (desc i ys).1, R (some (h,(desc i ys).2 ok)) := by
  cases ho with
  | @ok _ _ j args post good ret =>
    intro i he ys hy R hr
    have e : i = j := inj he
    subst i
    cases hy
    cases hr
    exact ⟨good,ret⟩
  | err _ bad => exact (hn bad).elim

theorem builtinInv {s a b xs Q} (h : Omni P g s (.callBuiltin a t b xs) Q) :
    b.omni P s.vals a t xs (mapToValHeapCondition s.lambdas Q) := by
  cases h; assumption

theorem pureStep {α : Type} {sgn : α → List Tp × Tp}
    {desc : {p : Prime} → (a : α) → HList (Tp.denote p) (sgn a).1 →
      (h : Prop) × (h → Tp.denote p (sgn a).2)}
    (i : α) (inj : Function.Injective sgn) {xs : HList D (sgn i).1}
    (good : (desc i xs).1) :
    Steps g (.callBuiltin (sgn i).1 (sgn i).2 (newGenericPureBuiltin sgn desc) xs)
      A A ((desc i xs).2 good) := by
  constructor
  · intro s Q h ho hn
    obtain ⟨_,r⟩ := pureInv (sgn := sgn) (desc := desc) inj (builtinInv ho)
      (fun he => hn he) i rfl xs HEq.rfl _ HEq.rfl
    exact ⟨trivial,s,h,r⟩
  · intro s h _
    exact .callBuiltin (genericPureOmni.ok (a := i) good ⟨s,rfl,h⟩)

end RLN

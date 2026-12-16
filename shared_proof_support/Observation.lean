import shared_proof_support.satisfiability.Hashes
open Lampe
namespace RLN

/-- Inversion of an Omni derivation. A postcondition which rules out failure
must hold on some return satisfying the stated guarantee. -/
def Ensures (Γ : Env) (s : S) {t : Tp} (e : E t) (k : S → V t → Prop) : Prop :=
  ∀ Q, Omni p Γ s e Q → Q none ∨ ∃ z x, k z x ∧ Q (some (z,x))

variable {Γ : Env} {s : S} {t u : Tp} {k : S → V t → Prop}

theorem chain {e : E u} {b : V u → E t}
    (h : Ensures Γ s e (fun s' v => Ensures Γ s' (b v) k)) :
    Ensures Γ s (.letIn e b) k := by
  intro Q run
  cases run with
  | letIn l r f =>
    rcases h _ l with bad | ⟨z,x,hx,hr⟩
    · exact .inl (f bad)
    · exact hx _ (r x z hr)

def Unique (Γ : Env) (d : FunctionDecl) :=
  Γ.functions.filter (fun f => f.name == d.name) = [d]

theorem invert {ats : List Tp} {gs : HList Kind.denote ks} {name} {args : HList V ats} {Q}
    (run : Omni p Γ s (.call ats t (.decl name ks gs) args) Q) :
    ∃ (f : Function) (_ : (⟨name,f⟩ : FunctionDecl) ∈ Γ.functions) (hk : f.generics = ks)
      (hi : (f.body V (hk ▸ gs)).argTps = ats)
      (ho : (f.body V (hk ▸ gs)).outTp = t),
        Omni p Γ s (ho ▸ (f.body V (hk ▸ gs)).body (hi ▸ args)) Q := by
  cases run with
  | callDecl eq mem hk hi ho body =>
    cases eq
    exact ⟨_,mem,hk,hi,ho,body⟩
  | callTrait eq => cases eq
  | callLambda eq => cases eq

theorem openCall (d : FunctionDecl) (uniq : Unique Γ d)
    {gs : HList Kind.denote d.fn.generics}
    {args : HList V (d.fn.body V gs).argTps}
    {post : S → V (d.fn.body V gs).outTp → Prop}
    (h : Ensures Γ s ((d.fn.body V gs).body args) post) :
    Ensures Γ s (d.call gs args) post := by
  intro Q run
  obtain ⟨f,mem,hk,hi,ho,body⟩ := invert run
  have same : (⟨d.name,f⟩ : FunctionDecl) ∈ Γ.functions.filter (fun f => f.name == d.name) :=
    List.mem_filter.mpr ⟨mem, by simp⟩
  rw [show Γ.functions.filter (fun f => f.name == d.name) = _ from uniq] at same
  have he : f = d.fn := congrArg FunctionDecl.fn (List.mem_singleton.mp same)
  subst f
  exact h _ body

theorem obsVar {x : V t} (h : k s x) : Ensures Γ s (.var x) k := by
  intro Q r
  cases r
  exact .inr ⟨s,x,h,by assumption⟩

theorem obsSkip {k : S → Unit → Prop} (h : k s ()) : Ensures Γ s .skip k := by
  intro Q r
  cases r
  exact .inr ⟨s,(),h,by assumption⟩

theorem obsCast {x : V u} [Builtin.CastTp u t]
    (h : k s (Builtin.CastTp.cast (p := p) (tp := u) (tp' := t) x)) :
    Ensures Γ s (.callBuiltin [u] t Builtin.cast h![x]) k := by
  intro Q r
  cases r with
  | callBuiltin r =>
    obtain ⟨_,hr⟩ := Builtin.castOmni_inv r
    exact .inr ⟨s,_,h,hr⟩

theorem obsLt {w : Nat} {a b : U w} {k : S → Bool → Prop}
    (h : k s (decide (a < b))) :
    Ensures Γ s (.callBuiltin [.u w,.u w] .bool Builtin.uLt h![a,b]) k := by
  intro Q r
  cases r with
  | callBuiltin r =>
    unfold Builtin.uLt Builtin.newGenericTotalPureBuiltin Builtin.newGenericPureBuiltin at r
    dsimp only at r
    cases r with
    | ok g hr => exact .inr ⟨s,_,h,hr⟩
    | err g => exact False.elim (g trivial)

theorem obsFn {ats r} {f : FuncRef ats r} {k : S → FuncRef ats r → Prop}
    (h : k s f) : Ensures Γ s (.fn ats r f) k := by
  intro Q run
  cases run
  exact .inr ⟨s,f,h,by assumption⟩

theorem obsField {n : Int} {k : S → Fp p → Prop}
    (h : k s n) : Ensures Γ s (.litNum .field n) k := by
  intro Q run
  cases run
  exact .inr ⟨s,_,h,by assumption⟩

theorem obsU {w} {n : Int} {k : S → U w → Prop}
    (h : k s n) : Ensures Γ s (.litNum (.u w) n) k := by
  intro Q run
  cases run
  exact .inr ⟨s,_,h,by assumption⟩

theorem obsassert {x : Bool} {k : S → V (.unit) → Prop}
    (h : ∀ _ : x = true, k s (())) :
    Ensures Γ s (.callBuiltin [.bool] (.unit) Builtin.assert h![x]) k := by
  intro Q run
  cases run with
  | callBuiltin r =>
    unfold Builtin.assert Builtin.newPureBuiltin Builtin.newGenericPureBuiltin at r
    dsimp only at r
    cases r with
    | ok g hr => exact .inr ⟨s,_,h (by simpa using g),hr⟩
    | err _ hr => exact .inl hr

theorem obsfAdd {a b : Fp p} {k : S → V (.field) → Prop}
    (h : k s (a+b)) :
    Ensures Γ s (.callBuiltin [.field,.field] (.field) Builtin.fAdd h![a,b]) k := by
  intro Q run
  cases run with
  | callBuiltin r =>
    unfold Builtin.fAdd Builtin.newTotalPureBuiltin Builtin.newGenericTotalPureBuiltin Builtin.newGenericPureBuiltin at r
    dsimp only at r
    cases r with
    | ok g hr => exact .inr ⟨s,_,h,hr⟩
    | err _ hr => exact .inl hr

theorem obsfMul {a b : Fp p} {k : S → V (.field) → Prop}
    (h : k s (a*b)) :
    Ensures Γ s (.callBuiltin [.field,.field] (.field) Builtin.fMul h![a,b]) k := by
  intro Q run
  cases run with
  | callBuiltin r =>
    unfold Builtin.fMul Builtin.newTotalPureBuiltin Builtin.newGenericTotalPureBuiltin Builtin.newGenericPureBuiltin at r
    dsimp only at r
    cases r with
    | ok g hr => exact .inr ⟨s,_,h,hr⟩
    | err _ hr => exact .inl hr

theorem obsfEq {a b : Fp p} {k : S → V (.bool) → Prop}
    (h : k s (decide (a=b))) :
    Ensures Γ s (.callBuiltin [.field,.field] (.bool) Builtin.fEq h![a,b]) k := by
  intro Q run
  cases run with
  | callBuiltin r =>
    unfold Builtin.fEq Builtin.newTotalPureBuiltin Builtin.newGenericTotalPureBuiltin Builtin.newGenericPureBuiltin at r
    dsimp only at r
    cases r with
    | ok g hr => exact .inr ⟨s,_,h,hr⟩
    | err _ hr => exact .inl hr

theorem obsuSub {w} {a b : U w} {k : S → V (.u w) → Prop}
    (h : ∀ _ : b ≤ a, k s (a-b)) :
    Ensures Γ s (.callBuiltin [.u w,.u w] (.u w) Builtin.uSub h![a,b]) k := by
  intro Q run
  cases run with
  | callBuiltin r =>
    unfold Builtin.uSub Builtin.newGenericPureBuiltin at r
    dsimp only at r
    cases r with
    | ok g hr => exact .inr ⟨s,_,h g,hr⟩
    | err _ hr => exact .inl hr

theorem obsarrayIndex {n i : U 32} {x : V (.array t n)} {k : S → V (t) → Prop}
    (h : ∀ g : i.toNat < n.toNat, k s (x.get ⟨i.toNat,g⟩)) :
    Ensures Γ s (.callBuiltin [.array t n, .u 32] (t) Builtin.arrayIndex h![x,i]) k := by
  intro Q run
  cases run with
  | callBuiltin r =>
    unfold Builtin.arrayIndex Builtin.newGenericPureBuiltin at r
    dsimp only at r
    cases r with
    | ok g hr => exact .inr ⟨s,_,h g,hr⟩
    | err _ hr => exact .inl hr

theorem obsmkArray {n : U 32} {ats} {xs : HList V ats} {k : S → V (.array t n) → Prop}
    (eq : ats = List.replicate n.toNat t) (h : k s (HList.toVec xs eq)) :
    Ensures Γ s (.callBuiltin ats (.array t n) Builtin.mkArray xs) k := by
  intro Q run
  cases run with
  | callBuiltin r =>
    unfold Builtin.mkArray Builtin.newGenericTotalPureBuiltin Builtin.newGenericPureBuiltin at r
    dsimp only at r
    cases r with
    | ok g hr => exact .inr ⟨s,_,h,hr⟩
    | err _ hr => exact .inl hr

theorem obsmakeData {name fields} {xs : HList V fields} {k : S → V (.tuple name fields) → Prop}
    (h : k s (HList.toTuple p xs name)) :
    Ensures Γ s (.callBuiltin fields (.tuple name fields) Builtin.makeData xs) k := by
  intro Q run
  cases run with
  | callBuiltin r =>
    unfold Builtin.makeData Builtin.newGenericTotalPureBuiltin Builtin.newGenericPureBuiltin at r
    dsimp only at r
    cases r with
    | ok g hr => exact .inr ⟨s,_,h,hr⟩
    | err _ hr => exact .inl hr

theorem obsgetMember {name fields} {m : Member t fields} {x : V (.tuple name fields)} {k : S → V (t) → Prop}
    (h : k s (Builtin.indexTpl x m)) :
    Ensures Γ s (.callBuiltin [.tuple name fields] (t) (Builtin.getMember m) h![x]) k := by
  intro Q run
  cases run with
  | callBuiltin r =>
    unfold Builtin.getMember Builtin.newGenericTotalPureBuiltin Builtin.newGenericPureBuiltin at r
    dsimp only at r
    cases r with
    | ok g hr => exact .inr ⟨s,_,h,hr⟩
    | err _ hr => exact .inl hr
end RLN

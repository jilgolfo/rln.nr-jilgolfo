import shared_proof_support.Steps
namespace RLN
open Lampe Lampe.Builtin
set_option maxHeartbeats 1500000
set_option maxRecDepth 4096
variable {g : Env} {t u : Tp} {A B : Inv} {G : Prop}

def Unique (g : Env) (d : FunctionDecl) :=
  ∀ x ∈ g.functions, x.name = d.name → x = d

theorem callInv (d : FunctionDecl) (only : Unique g d) {a s Q}
    (gs : HList Kind.denote d.fn.generics) (xs : HList D a)
    (h : Omni P g s (.call a t (.decl d.name d.fn.generics gs) xs) Q) :
    ∃ (hi : (d.fn.body D gs).argTps = a) (ho : (d.fn.body D gs).outTp = t),
      Omni P g s (ho ▸ (d.fn.body D gs).body (hi.symm ▸ xs)) Q := by
  cases h with
  | callLambda he => cases he
  | callTrait he => cases he
  | callDecl he hm hk hi ho hb =>
    cases he
    have e := congrArg FunctionDecl.fn (only _ hm rfl)
    dsimp at e
    rename_i f
    subst f
    exact ⟨hi,ho,hb⟩

theorem declStep (d : FunctionDecl) (mem : d ∈ g.functions) (only : Unique g d)
    {gs : HList Kind.denote d.fn.generics} {xs : HList D (d.fn.body D gs).argTps}
    {v : D (d.fn.body D gs).outTp}
    (b : Steps g ((d.fn.body D gs).body xs) A B v G) :
    Steps g (d.call gs xs) A B v G := by
  constructor
  · intro s Q h ho hn
    obtain ⟨hi,he,hb⟩ := callInv d only gs xs ho
    exact b.must h hb hn
  · intro s h ok
    cases s
    exact .callDecl («fn» := d.fn) rfl mem rfl rfl rfl (b.can h ok)

theorem memUnique {ls : List FunctionDecl} {d : FunctionDecl}
    (h : d ∈ ls) (n : (ls.map FunctionDecl.name).count d.name = 1) :
    ∀ x ∈ ls, x.name = d.name → x = d := by
  induction ls with
  | nil => simp at h
  | cons a l ih =>
    rw [List.map_cons,List.count_cons] at n
    by_cases ha : a.name = d.name
    · simp [ha] at n
      have neg : d.name ∉ l.map FunctionDecl.name := List.count_eq_zero.mp n
      have no : ∀ x ∈ l, x.name ≠ d.name := fun x hx e => neg (List.mem_map.mpr ⟨x,hx,e⟩)
      rcases List.mem_cons.mp h with e|e
      · intro x hx ex
        rcases List.mem_cons.mp hx with hx|hx
        · exact hx.trans e.symm
        · exact (no _ hx ex).elim
      · exact (no _ e rfl).elim
    · have h' := (List.mem_cons.mp h).resolve_left (fun e => ha (congrArg _ e.symm))
      intro x hx he
      apply ih h' _ x _ he
      · simpa [ha,Ne.symm ha] using n
      · exact (List.mem_cons.mp hx).resolve_left fun e => ha (e ▸ he)

theorem arrStep {n : U 32} {xs : HList D (List.replicate n.toNat t)} :
    Steps g (.callBuiltin _ (.array t n) Builtin.mkArray xs) A A (HList.toVec xs rfl) := by
  exact pureStep (sgn := fun (a : U 32 × Tp) => (List.replicate a.1.toNat a.2, .array a.2 a.1))
    (desc := fun _ args => ⟨True,fun _ => HList.toVec args rfl⟩)
    (xs := xs) (n,t) (by rintro ⟨a,b⟩ ⟨c,d⟩ h; simp at h; simp_all) trivial

theorem indexStep {n : U 32} {a : D (.array t n)} {i : U 32} (h : i.toNat < n.toNat) :
    Steps g (.callBuiltin [.array t n,.u 32] t arrayIndex h![a,i]) A A (a.get ⟨i.toNat,h⟩) := by
  exact pureStep (sgn := fun (tp,n) => ([.array tp n,.u 32],tp))
    (desc := fun (_,n) h![l,i] => ⟨i.toNat < n.toNat,fun h => l.get ⟨i.toNat,h⟩⟩)
    (xs := h![a,i]) (t,n) (by rintro ⟨a,b⟩ ⟨c,d⟩ h; simp at h; simp_all) h

theorem lenStep {n : U 32} {a : D (.array t n)} :
    Steps g (.callBuiltin [.array t n] (.u 32) arrayLen h![a]) A A n := by
  exact pureStep (sgn := arrayLenSgn) (desc := @arrayLenDesc) (xs := h![a])
    (ArrayLenCase.array t n) (by intro i j h; cases i <;> cases j <;> simp [arrayLenSgn] at * <;> simp_all) trivial

theorem dataStep {name : Option String} {ts : List Tp} {xs : HList D ts} :
    Steps g (.callBuiltin ts (.tuple name ts) makeData xs) A A (HList.toTuple P xs name) := by
  exact pureStep (sgn := fun (n,l) => (l,.tuple n l))
    (desc := fun {p} (n,_) args => ⟨True,fun _ => HList.toTuple p args n⟩)
    (xs := xs) (name,ts) (by rintro ⟨a,b⟩ ⟨c,d⟩ h; simp at h; simp_all) trivial

theorem uLtStep {x y : D (.u 32)} :
    Steps g (.callBuiltin [.u 32,.u 32] (.bool) uLt h![x,y]) A A (decide (x < y)) := by
  exact pureStep (sgn := fun (s : Nat) => ([.u s,.u s],.bool))
    (desc := fun _ xs => ⟨True,fun _ => match xs with | h![x,y] => decide (x < y)⟩)
    (xs := h![x,y]) 32 (by intro a b h; simp at h; exact h) trivial

theorem totalStep {a : List Tp} {xs : HList D a}
    (func : {p : Prime} → HList (Tp.denote p) a → Tp.denote p t) :
    Steps g (.callBuiltin a t (newTotalPureBuiltin (a,t) func) xs) A A (func xs) :=
  pureStep (sgn := fun (_ : Unit) => (a,t))
    (desc := fun _ ys => ⟨True,fun _ => func ys⟩)
    (xs := xs) () (fun _ _ _ => Subsingleton.elim _ _) trivial

theorem fEqStep {x y : F} :
    Steps g (.callBuiltin [.field,.field] .bool fEq h![x,y]) A A (decide (x = y)) :=
  totalStep (a := [.field,.field]) (t := .bool) (xs := h![x,y]) (fun h![u,v] => decide (u = v))

theorem fAddStep {x y : F} :
    Steps g (.callBuiltin [.field,.field] .field fAdd h![x,y]) A A (x + y) :=
  totalStep (a := [.field,.field]) (t := .field) (xs := h![x,y]) (fun h![u,v] => u + v)

theorem fMulStep {x y : F} :
    Steps g (.callBuiltin [.field,.field] .field fMul h![x,y]) A A (x * y) :=
  totalStep (a := [.field,.field]) (t := .field) (xs := h![x,y]) (fun h![u,v] => u * v)

theorem uSubStep {x y : D (.u 32)} (h : y ≤ x) :
    Steps g (.callBuiltin [.u 32,.u 32] (.u 32) uSub h![x,y]) A A (x-y) := by
  exact pureStep (sgn := fun (s : Nat) => ([.u s,.u s],.u s))
    (desc := fun _ h![x,y] => ⟨y ≤ x,fun _ => x-y⟩)
    (xs := h![x,y]) 32 (by intro a b h; simp at h; exact h) h
end RLN

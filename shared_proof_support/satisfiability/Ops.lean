import shared_proof_support.satisfiability.Core
set_option maxRecDepth 8192
set_option maxHeartbeats 2000000
open Lampe Lampe.Builtin
namespace RLN
variable (g : Env) (c : Ctx)

def atom (t : Tp) (e : E t) (v : D t)
    (ok : ∀ st Q, Q (some (st,v)) → Omni P g st e Q) : Plan g c t where
  src _ := e
  run s := some (v,s)
  sound := by
    intro r s st w s' h eq
    cases eq
    exact ok _ _ ⟨st,rfl,h,fun _ _ _ => rfl⟩

def varP (t : Tp) (v : D t) := atom g c t (.var v) v fun _ _ h => .var h
def skipP := atom g c .unit .skip () fun _ _ h => .skip h
def litF (n : Int) := atom g c .field (.litNum .field n) n fun _ _ h => .litField h
def litU (s : Nat) (n : Int) := atom g c (.u s) (.litNum (.u s) n) n fun _ _ h => .litU h
def constU (s : Nat) (n : U s) := atom g c (.u s) (.constU n) n fun _ _ h => .constU h

def fnP (a : List Tp) (t u : Tp) (f : FuncRef a t) (b : c.R → FuncRef a t → E u)
    (p : Plan g c u) (eq : ∀ r, p.src r = b r f) : Plan g c u where
  src r := .letIn (.fn a t f) (b r)
  run := p.run
  sound := by
    intro r s st w s' h he
    apply Omni.letIn (Q₁ := fun z => z = some (st,f)) (.fn rfl)
    · intro v m hv
      cases hv
      rw [← eq]
      exact p.sound h he
    · intro h; cases h

def invoke (d : FunctionDecl) (mem : d ∈ g.functions) (gs : HList Kind.denote d.fn.generics)
    (args : HList D (d.fn.body D gs).argTps)
    (p : Plan g empty (d.fn.body D gs).outTp) (he : p.src () = (d.fn.body D gs).body args) :
    Plan g c (d.fn.body D gs).outTp where
  src _ := d.call gs args
  run s := (p.run ()).map fun v => (v.1,s)
  sound := by
    intro r s st v s' h e
    obtain ⟨⟨y,m⟩,hp,eq⟩ := Option.map_eq_some_iff.mp e
    cases eq
    cases st
    apply Omni.callDecl («fn» := d.fn) rfl mem rfl rfl rfl
    rw [← he]
    apply p.use (r := ()) (s := ()) (by trivial) hp
    intro f _ k
    exact ⟨f,rfl,c.preserve h (fun a ha => k a (fun z => z) (c.live h ha)),fun a _ => k a (fun z => z)⟩

def checkP (t : Tp) (e : E t) (condition : Prop) [Decidable condition] (val : condition → D t)
    (ok : ∀ st Q (h : condition), Q (some (st,val h)) → Omni P g st e Q) : Plan g c t where
  src _ := e
  run s := if h : condition then some (val h,s) else none
  sound := by
    intro r s st v s' hs eq
    split at eq
    · rename_i h; cases eq; exact ok _ _ h ⟨st,rfl,hs,fun _ _ _ => rfl⟩
    · cases eq

def castP (t u : Tp) [CastTp t u] (x : D t) :=
  atom g c u (.callBuiltin [t] u Builtin.cast h![x]) (CastTp.cast x)
    fun _ _ h => .callBuiltin (castOmni.ok h)

def bitsP (n : U 32) (x : D .field) :=
  let b := Fp.toBitsLE n.toNat x
  checkP g c (.array (.u 1) n) (.callBuiltin [.field] _ toLeBits h![x])
    (x = (RadixVec.ofDigitsLE (r := 2) (b.map BitVec.toFin)).val) (fun _ => b) (by
      intro st Q h hQ
      apply Omni.callBuiltin
      apply genericOmni.ok (a := n) (val := b)
      · exact h
      · exact hQ)

def fAddP  (x : D (.field)) (y : D (.field)) :=
  atom g c (.field) (.callBuiltin [.field,.field] (.field) Builtin.fAdd h![x,y]) (x + y) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := ()) ?_ ?_
    · exact True.intro
    · exact hQ)

def fSubP  (x : D (.field)) (y : D (.field)) :=
  atom g c (.field) (.callBuiltin [.field,.field] (.field) Builtin.fSub h![x,y]) (x - y) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := ()) ?_ ?_
    · exact True.intro
    · exact hQ)

def fMulP  (x : D (.field)) (y : D (.field)) :=
  atom g c (.field) (.callBuiltin [.field,.field] (.field) Builtin.fMul h![x,y]) (x * y) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := ()) ?_ ?_
    · exact True.intro
    · exact hQ)

def fEqP  (x : D (.field)) (y : D (.field)) :=
  atom g c (.bool) (.callBuiltin [.field,.field] (.bool) Builtin.fEq h![x,y]) (decide (x = y)) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := ()) ?_ ?_
    · exact True.intro
    · exact hQ)

def fNeqP  (x : D (.field)) (y : D (.field)) :=
  atom g c (.bool) (.callBuiltin [.field,.field] (.bool) Builtin.fNeq h![x,y]) (x != y) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := ()) ?_ ?_
    · exact True.intro
    · exact hQ)

def bNotP  (x : D (.bool)) :=
  atom g c (.bool) (.callBuiltin [.bool] (.bool) Builtin.bNot h![x]) (!x) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := ()) ?_ ?_
    · exact True.intro
    · exact hQ)

def assertP  (x : D (.bool)) :=
  checkP g c (.unit) (.callBuiltin [.bool] (.unit) Builtin.assert h![x]) ((x == true) = true) (fun h => ()) (by
    intro st Q h hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := ()) ?_ ?_
    · exact h
    · exact hQ)

def isUnconstrainedP   :=
  atom g c (.bool) (.callBuiltin [] (.bool) Builtin.isUnconstrained h![]) (false) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := ()) ?_ ?_
    · exact True.intro
    · exact hQ)

def modulusLeBitsP   :=
  atom g c (.vector (.u 1)) (.callBuiltin [] (.vector (.u 1)) Builtin.modulusLeBits h![]) ((RadixVec.toDigitsLE' 2 P.natVal).map BitVec.ofFin) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := ()) ?_ ?_
    · exact True.intro
    · exact hQ)

def arrayLenP (t : Tp) (n : U 32) (x : D (.array t n)) :=
  atom g c (.u 32) (.callBuiltin [.array t n] (.u 32) Builtin.arrayLen h![x]) (n) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := ArrayLenCase.array t n) ?_ ?_
    · exact True.intro
    · exact hQ)

def arrayLenVP (t : Tp) (x : D (.vector t)) :=
  checkP g c (.u 32) (.callBuiltin [.vector t] (.u 32) Builtin.arrayLen h![x]) (x.length < 2 ^ 32) (fun h => BitVec.ofNatLT x.length h) (by
    intro st Q h hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := ArrayLenCase.vector t) ?_ ?_
    · exact h
    · exact hQ)

def arrayIndexP (t : Tp) (n : U 32) (x : D (.array t n)) (y : D (.u 32)) :=
  checkP g c (t) (.callBuiltin [.array t n,.u 32] (t) Builtin.arrayIndex h![x,y]) (y.toNat < n.toNat) (fun h => x.get ⟨y.toNat,h⟩) (by
    intro st Q h hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := (t,n)) ?_ ?_
    · exact h
    · exact hQ)

def vectorIndexP (t : Tp) (x : D (.vector t)) (y : D (.u 32)) :=
  checkP g c (t) (.callBuiltin [.vector t,.u 32] (t) Builtin.vectorIndex h![x,y]) (y.toNat < x.length) (fun h => x.get ⟨y.toNat,h⟩) (by
    intro st Q h hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := t) ?_ ?_
    · exact h
    · exact hQ)

def mkRepeatedArrayP (t : Tp) (n : U 32) (x : D (t)) :=
  atom g c (.array t n) (.callBuiltin [t] (.array t n) Builtin.mkRepeatedArray h![x]) (List.Vector.replicate n.toNat x) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := (n,t)) ?_ ?_
    · exact True.intro
    · exact hQ)

def mkArrayP (t : Tp) (n : U 32) (xs : HList D (List.replicate n.toNat t)) :=
  atom g c (.array t n) (.callBuiltin (List.replicate n.toNat t) (.array t n) Builtin.mkArray xs) (HList.toVec xs rfl) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := (n,t)) ?_ ?_
    · exact True.intro
    · exact hQ)

def getMemberP (t : Tp) (name : Option String) (ts : List Tp) (mem : Member t ts) (x : D (.tuple name ts)) :=
  atom g c (t) (.callBuiltin [.tuple name ts] (t) (Builtin.getMember mem) h![x]) (indexTpl x mem) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := name) ?_ ?_
    · exact True.intro
    · exact hQ)

def makeDataP (name : Option String) (ts : List Tp) (xs : HList D (ts)) :=
  atom g c (.tuple name ts) (.callBuiltin (ts) (.tuple name ts) Builtin.makeData xs) (HList.toTuple P xs name) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := (name,ts)) ?_ ?_
    · exact True.intro
    · exact hQ)

def uAddP (s : Nat) (x : D (.u s)) (y : D (.u s)) :=
  checkP g c (.u s) (.callBuiltin [.u s,.u s] (.u s) Builtin.uAdd h![x,y]) (x.toNat + y.toNat < 2^s) (fun h => x+y) (by
    intro st Q h hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := s) ?_ ?_
    · exact h
    · exact hQ)

def uSubP (s : Nat) (x : D (.u s)) (y : D (.u s)) :=
  checkP g c (.u s) (.callBuiltin [.u s,.u s] (.u s) Builtin.uSub h![x,y]) (y ≤ x) (fun h => x-y) (by
    intro st Q h hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := s) ?_ ?_
    · exact h
    · exact hQ)

def uMulP (s : Nat) (x : D (.u s)) (y : D (.u s)) :=
  checkP g c (.u s) (.callBuiltin [.u s,.u s] (.u s) Builtin.uMul h![x,y]) (x.toNat * y.toNat < 2^s) (fun h => x*y) (by
    intro st Q h hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := s) ?_ ?_
    · exact h
    · exact hQ)

def uDivP (s : Nat) (x : D (.u s)) (y : D (.u s)) :=
  checkP g c (.u s) (.callBuiltin [.u s,.u s] (.u s) Builtin.uDiv h![x,y]) (y ≠ 0) (fun h => x.udiv y) (by
    intro st Q h hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := s) ?_ ?_
    · exact h
    · exact hQ)

def uEqP (s : Nat) (x : D (.u s)) (y : D (.u s)) :=
  atom g c (.bool) (.callBuiltin [.u s,.u s] (.bool) Builtin.uEq h![x,y]) (decide (x = y)) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := s) ?_ ?_
    · exact True.intro
    · exact hQ)

def uNeqP (s : Nat) (x : D (.u s)) (y : D (.u s)) :=
  atom g c (.bool) (.callBuiltin [.u s,.u s] (.bool) Builtin.uNeq h![x,y]) (decide (x ≠ y)) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := s) ?_ ?_
    · exact True.intro
    · exact hQ)

def uLtP (s : Nat) (x : D (.u s)) (y : D (.u s)) :=
  atom g c (.bool) (.callBuiltin [.u s,.u s] (.bool) Builtin.uLt h![x,y]) (decide (x < y)) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := s) ?_ ?_
    · exact True.intro
    · exact hQ)

def uLeqP (s : Nat) (x : D (.u s)) (y : D (.u s)) :=
  atom g c (.bool) (.callBuiltin [.u s,.u s] (.bool) Builtin.uLeq h![x,y]) (decide (x ≤ y)) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := s) ?_ ?_
    · exact True.intro
    · exact hQ)

def uAndP (s : Nat) (x : D (.u s)) (y : D (.u s)) :=
  atom g c (.u s) (.callBuiltin [.u s,.u s] (.u s) Builtin.uAnd h![x,y]) (x &&& y) (by
    intro st Q hQ
    apply Omni.callBuiltin
    refine genericPureOmni.ok (a := s) ?_ ?_
    · exact True.intro
    · exact hQ)
end RLN

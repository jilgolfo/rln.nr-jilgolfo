import shared_proof_support.satisfiability.Execution
open Lampe
namespace RLN
variable {Γ : Env} {ts : List Tp} {vs : M ts} {t u : Tp}

theorem valStep {x : V t} {k : M ts → V t → Prop} (h : k vs x) :
    Run Γ vs (fun _ => .var x) k := pureStep (fun _ => .var rfl) h

theorem skipStep {k : M ts → Unit → Prop} (h : k vs ()) :
    Run Γ vs (fun _ => .skip) k := pureStep (fun _ => .skip rfl) h

theorem litF {n : Int} {k : M ts → Fp p → Prop} (h : k vs n) :
    Run Γ vs (fun _ => .litNum .field n) k := pureStep (fun _ => .litField rfl) h

theorem litU {n : Int} {w : Nat} {k : M ts → U w → Prop} (h : k vs n) :
    Run Γ vs (fun _ => .litNum (.u w) n) k := pureStep (fun _ => .litU rfl) h

theorem constU {w : Nat} {n : U w} {k : M ts → U w → Prop} (h : k vs n) :
    Run Γ vs (fun _ => .constU n) k := pureStep (fun _ => .constU rfl) h

theorem fnStep {ats t} {x : FuncRef ats t} {k : M ts → FuncRef ats t → Prop} (h : k vs x) :
    Run Γ vs (fun _ => .fn ats t x) k := pureStep (fun _ => .fn rfl) h

theorem castStep {x : V u} [Builtin.CastTp u t] {k : M ts → V t → Prop}
    (h : k vs (Builtin.CastTp.cast (p := p) (tp := u) (tp' := t) x)) :
    Run Γ vs (fun _ => .callBuiltin [u] t Builtin.cast h![x]) k :=
  pureStep (fun _ => .callBuiltin (Builtin.castOmni.ok rfl)) h

theorem fAddStep {a b : Fp p} {k : M ts → V (.field) → Prop}
    (h : k vs (a + b)) :
    Run Γ vs (fun _ => .callBuiltin [.field, .field] (.field) Builtin.fAdd h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := ()) trivial
  rfl

theorem fMulStep {a b : Fp p} {k : M ts → V (.field) → Prop}
    (h : k vs (a * b)) :
    Run Γ vs (fun _ => .callBuiltin [.field, .field] (.field) Builtin.fMul h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := ()) trivial
  rfl

theorem fSubStep {a b : Fp p} {k : M ts → V (.field) → Prop}
    (h : k vs (a - b)) :
    Run Γ vs (fun _ => .callBuiltin [.field, .field] (.field) Builtin.fSub h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := ()) trivial
  rfl

theorem fEqStep {a b : Fp p} {k : M ts → V (.bool) → Prop}
    (h : k vs (decide (a = b))) :
    Run Γ vs (fun _ => .callBuiltin [.field, .field] (.bool) Builtin.fEq h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := ()) trivial
  rfl

theorem fNeqStep {a b : Fp p} {k : M ts → V (.bool) → Prop}
    (h : k vs (a != b)) :
    Run Γ vs (fun _ => .callBuiltin [.field, .field] (.bool) Builtin.fNeq h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := ()) trivial
  rfl

theorem uAndStep {w : Nat} {a b : U w} {k : M ts → V (.u w) → Prop}
    (h : k vs (a &&& b)) :
    Run Γ vs (fun _ => .callBuiltin [.u w, .u w] (.u w) Builtin.uAnd h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := w) trivial
  rfl

theorem uLtStep {w : Nat} {a b : U w} {k : M ts → V (.bool) → Prop}
    (h : k vs (decide (a < b))) :
    Run Γ vs (fun _ => .callBuiltin [.u w, .u w] (.bool) Builtin.uLt h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := w) trivial
  rfl

theorem uEqStep {w : Nat} {a b : U w} {k : M ts → V (.bool) → Prop}
    (h : k vs (decide (a = b))) :
    Run Γ vs (fun _ => .callBuiltin [.u w, .u w] (.bool) Builtin.uEq h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := w) trivial
  rfl

theorem uNeqStep {w : Nat} {a b : U w} {k : M ts → V (.bool) → Prop}
    (h : k vs (decide (a ≠ b))) :
    Run Γ vs (fun _ => .callBuiltin [.u w, .u w] (.bool) Builtin.uNeq h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := w) trivial
  rfl

theorem uLeqStep {w : Nat} {a b : U w} {k : M ts → V (.bool) → Prop}
    (h : k vs (decide (a ≤ b))) :
    Run Γ vs (fun _ => .callBuiltin [.u w, .u w] (.bool) Builtin.uLeq h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := w) trivial
  rfl

theorem uAddStep {w : Nat} {a b : U w} {k : M ts → V (.u w) → Prop}
    (g : a.toNat + b.toNat < 2 ^ w) (h : k vs (a + b)) :
    Run Γ vs (fun _ => .callBuiltin [.u w, .u w] (.u w) Builtin.uAdd h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := w) g
  rfl

theorem uMulStep {w : Nat} {a b : U w} {k : M ts → V (.u w) → Prop}
    (g : a.toNat * b.toNat < 2 ^ w) (h : k vs (a * b)) :
    Run Γ vs (fun _ => .callBuiltin [.u w, .u w] (.u w) Builtin.uMul h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := w) g
  rfl

theorem uSubStep {w : Nat} {a b : U w} {k : M ts → V (.u w) → Prop}
    (g : b ≤ a) (h : k vs (a - b)) :
    Run Γ vs (fun _ => .callBuiltin [.u w, .u w] (.u w) Builtin.uSub h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := w) g
  rfl

theorem uDivStep {w : Nat} {a b : U w} {k : M ts → V (.u w) → Prop}
    (g : b ≠ 0) (h : k vs (a.udiv b)) :
    Run Γ vs (fun _ => .callBuiltin [.u w, .u w] (.u w) Builtin.uDiv h![a,b]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := w) g
  rfl

theorem assertStep {x : Bool} {k : M ts → V (.unit) → Prop}
    (g : x = true) (h : k vs (())) :
    Run Γ vs (fun _ => .callBuiltin [.bool] (.unit) Builtin.assert h![x]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := ()) (by change (x == true) = true; rw [g]; rfl)
  rfl

theorem bNotStep {x : Bool} {k : M ts → V (.bool) → Prop}
    (h : k vs (!x)) :
    Run Γ vs (fun _ => .callBuiltin [.bool] (.bool) Builtin.bNot h![x]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := ()) trivial
  rfl

theorem isUnconstrainedStep  {k : M ts → V (.bool) → Prop}
    (h : k vs (false)) :
    Run Γ vs (fun _ => .callBuiltin [] (.bool) Builtin.isUnconstrained h![]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := ()) trivial
  rfl

theorem modulusExec (q : Prime) (Γ : Env) (s : State q) :
    Omni q Γ s (.callBuiltin [] (.vector (.u 1)) Builtin.modulusLeBits h![])
      (fun r => r = some (s,(RadixVec.toDigitsLE' 2 q.natVal).map BitVec.ofFin)) := by
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := ()) trivial
  rfl

theorem modulusLeBitsStep  {k : M ts → V (.vector (.u 1)) → Prop}
    (h : k vs ((RadixVec.toDigitsLE' 2 p.natVal).map BitVec.ofFin)) :
    Run Γ vs (fun _ => .callBuiltin [] (.vector (.u 1)) Builtin.modulusLeBits h![]) k :=
  pureStep (modulusExec p Γ) h

theorem arrayIndexStep {n i : U 32} {x : V (.array t n)} {k : M ts → V (t) → Prop}
    (g : i.toNat < n.toNat) (h : k vs (x.get ⟨i.toNat,g⟩)) :
    Run Γ vs (fun _ => .callBuiltin [.array t n, .u 32] (t) Builtin.arrayIndex h![x,i]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := (t,n)) g
  rfl

theorem arrayLenStep {n : U 32} {x : V (.array t n)} {k : M ts → V (.u 32) → Prop}
    (h : k vs (n)) :
    Run Γ vs (fun _ => .callBuiltin [.array t n] (.u 32) Builtin.arrayLen h![x]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := Builtin.ArrayLenCase.array t n) trivial
  rfl

theorem vectorLenStep {x : V (.vector t)} {k : M ts → V (.u 32) → Prop}
    (g : x.length < 2 ^ 32) (h : k vs (BitVec.ofNatLT x.length g)) :
    Run Γ vs (fun _ => .callBuiltin [.vector t] (.u 32) Builtin.arrayLen h![x]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := Builtin.ArrayLenCase.vector t) g
  rfl

theorem mkRepeatedArrayStep {n : U 32} {x : V t} {k : M ts → V (.array t n) → Prop}
    (h : k vs (List.Vector.replicate n.toNat x)) :
    Run Γ vs (fun _ => .callBuiltin [t] (.array t n) Builtin.mkRepeatedArray h![x]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := (n,t)) trivial
  rfl

theorem mkArrayStep {n : U 32} {xs : HList V (List.replicate n.toNat t)} {k : M ts → V (.array t n) → Prop}
    (h : k vs (HList.toVec xs rfl)) :
    Run Γ vs (fun _ => .callBuiltin (List.replicate n.toNat t) (.array t n) Builtin.mkArray xs) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := (n,t)) trivial
  rfl

theorem makeDataStep {name fields} {xs : HList V fields} {k : M ts → V (.tuple name fields) → Prop}
    (h : k vs (HList.toTuple p xs name)) :
    Run Γ vs (fun _ => .callBuiltin (fields) (.tuple name fields) Builtin.makeData xs) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := (name,fields)) trivial
  rfl

theorem getMemberStep {name fields} {m : Member t fields} {x : V (.tuple name fields)} {k : M ts → V (t) → Prop}
    (h : k vs (Builtin.indexTpl x m)) :
    Run Γ vs (fun _ => .callBuiltin [.tuple name fields] (t) (Builtin.getMember m) h![x]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericPureOmni.ok (a := name) trivial
  rfl
end RLN

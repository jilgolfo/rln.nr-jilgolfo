import shared_proof_support.satisfiability.Mutable
import shared_proof_support.satisfiability.Primitives
open Lampe
namespace RLN

theorem scalar {Γ : Env} {t ts} {vs : M (t :: ts)} {k : M (t :: ts) → Unit → Prop}
    {x : V t} (h : k (x,vs.2) ()) :
    Run Γ vs (fun a => .callBuiltin [.ref t,t] .unit
      (Builtin.modifyLens (rep := V) (tp₁ := t) .nil)
      h![Ref.mk t a.1 .nil,x]) k :=
  write1 (y := x) rfl h

theorem fieldBind {Γ : Env} {t ts} {vs : M ts} {k : M ts → V t → Prop}
    {n : Int} {b : A ts → Fp p → E t}
    (h : Run Γ vs (fun a => b a n) k) :
    Run Γ vs (fun a => .letIn (.litNum .field n) (b a)) k :=
  bind (litF h)

open Lean Meta Elab Tactic in
/-- Select a proved rule from the head of the generated expression.
Leaves function summaries, invariants and all arithmetic obligations to the caller. -/
elab "execStep" : tactic => liftMetaTactic fun g => do
  let goal ← whnf (← g.getType)
  unless goal.isAppOf ``Run do failure
  let e := goal.getAppArgs[4]!
  let body ← whnf (mkApp e (← mkFreshExprMVar (← whnf (← inferType e)).bindingDomain!))
  let head := body.getAppFn.constName?.getD .anonymous
  let mut names := #[]
  match head with
  | ``Lampe.Expr.letIn =>
    let rhs ← whnf body.getAppArgs[3]!
    if rhs.isAppOf ``Lampe.Expr.callBuiltin && rhs.getAppArgs[3]!.isAppOf ``Builtin.ref then
      names := #[``alloc]
    else if rhs.isAppOf ``Lampe.Expr.litNum && rhs.getAppArgs[1]!.isAppOf ``Tp.field then
      names := #[``fieldBind]
    else names := #[``RLN.bind]
  | ``Lampe.Expr.litNum => names := #[``litU, ``litF]
  | ``Lampe.Expr.constU => names := #[``constU]
  | ``Lampe.Expr.var => names := #[``valStep]
  | ``Lampe.Expr.skip => names := #[``skipStep]
  | ``Lampe.Expr.«fn» => names := #[``fnStep]
  | ``Lampe.Expr.callBuiltin =>
    let op := body.getAppArgs[3]!.getAppFn.constName?.getD .anonymous
    match op with
    | ``Builtin.readRef => names := #[``read1,``read2]
    | ``Builtin.modifyLens => names := #[``set1,``set2,``scalar]
    | ``Builtin.arrayLen => names := #[``arrayLenStep,``vectorLenStep]
    | _ => names := #[Name.str `RLN (op.getString! ++ "Step")]
  | _ => failure
  for n in names do
    if (← getEnv).contains n then
      try return ← g.apply (← mkConstWithFreshMVarLevels n)
      catch _ => pure ()
  failure

macro "execute" : tactic => `(tactic|
  repeat' first | execStep | apply RLN.iterateAll | (intro) | exact True.intro)

end RLN

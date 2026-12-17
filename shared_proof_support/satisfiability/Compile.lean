import shared_proof_support.satisfiability.Ops

namespace RLN
open Lampe
def env (withdraw : Bool) : Env :=
  if withdraw then «withdraw-0.0.0».env else «signal-0.0.0».env

def trueP (g : Env) (c : Ctx) := atom g c .bool (.litNum .bool 1) true fun _ _ h => .litTrue h

def body (d : FunctionDecl) (gs : HList Kind.denote d.fn.generics)
    (xs : HList D (d.fn.body D gs).argTps) := (d.fn.body D gs).body xs

/- Elaboration only. Reconstruct the expression with verified combinators.
Every call must discharge membership and exact body equality in invoke. -/
 
namespace Build
open Lean Lean.Meta
abbrev Term := Lean.Expr
abbrev Locs := Array (Term × Term)

partial def items (e : Term) : MetaM (Array Term) := do
  let a ← whnf e
  if a.isAppOf ``HList.nil then return #[]
  unless a.isAppOf ``HList.cons do throwError "expected HList"
  return #[a.getAppArgs[4]!] ++ (← items a.appArg!)

def argType (a : Term) : MetaM Term := do
  let x ← whnf a
  unless x.isAppOf ``List.cons do throwError "missing argument type"
  return ← whnf x.getAppArgs[1]!

def slot (ls : Locs) (x : Term) : MetaM Term := do
  for (v,l) in ls do
    if v == x then return l
  throwError "unbound reference {x}"

def builtin (g c : Term) (ls : Locs) (a t b xs : Term) : MetaM Term := do
  let nm := b.getAppFn.constName!
  let mk := fun name args => mkAppN (mkConst name) (#[g,c] ++ args)
  let tp ← whnf t
  if nm == ``Builtin.mkArray then return mk ``mkArrayP #[tp.getAppArgs[0]!,tp.appArg!,xs]
  if nm == ``Builtin.makeData then return mk ``makeDataP #[tp.getAppArgs[0]!,tp.appArg!,xs]
  let vs ← items xs
  let f := Name.str `RLN (nm.getString! ++ "P")
  if nm == ``Builtin.readRef then return mk ``readP #[t,← slot ls vs[0]!]
  if nm == ``Builtin.writeRef then
    return mk ``writeP #[(← argType a).appArg!,← slot ls vs[0]!,vs[1]!]
  if nm == ``Builtin.modifyLens then
    return mk ``modifyP #[(← argType a).appArg!,b.getAppArgs[2]!,← slot ls vs[0]!,b.appArg!,vs[1]!]
  if nm == ``Builtin.cast then
    let atp ← argType a
    let inst ← synthInstance (mkApp2 (mkConst ``Builtin.CastTp) atp tp)
    return mk ``castP #[atp,tp,inst,vs[0]!]
  if nm == ``Builtin.mkRepeatedArray then return mk f (tp.getAppArgs ++ vs)
  if nm == ``Builtin.toLeBits then return mk ``bitsP (#[tp.appArg!] ++ vs)
  if nm == ``Builtin.getMember then
    let atp ← argType a
    return mk f (#[tp] ++ atp.getAppArgs ++ #[b.appArg!] ++ vs)
  if nm == ``Builtin.arrayIndex || nm == ``Builtin.arrayLen || nm == ``Builtin.vectorIndex then
    let atp ← argType a
    let n := if nm == ``Builtin.arrayLen && atp.isAppOf ``Tp.vector then ``arrayLenVP else f
    return mk n (atp.getAppArgs ++ vs)
  if nm.getString!.startsWith "u" then return mk f (#[(← argType a).appArg!] ++ vs)
  unless (← getEnv).contains f do throwError "unsupported builtin {nm}"
  return mk f vs

partial def build (wd g c : Term) (ls : Locs) (e : Term) : MetaM Term := do
  let x ← whnf e
  let n := x.getAppFn.constName!
  let a := x.getAppArgs
  let mk := fun name args => mkAppN (mkConst name) (#[g,c] ++ args)
  if n == ``Lampe.Expr.skip then return mk ``skipP #[]
  if n == ``Lampe.Expr.var then return mk ``varP #[a[1]!,a[2]!]
  if n == ``Lampe.Expr.constU then return mk ``constU #[a[1]!,a[2]!]
  if n == ``Lampe.Expr.litNum then
    let t ← whnf a[1]!
    if t.isAppOf ``Tp.bool then return mk ``trueP #[]
    if t.isAppOf ``Tp.field then return mk ``litF #[a[2]!]
    if t.isAppOf ``Tp.u then return mk ``litU #[t.appArg!,a[2]!]
    throwError "unsupported literal {t}"
  if n == ``Lampe.Expr.callBuiltin then return ← builtin g c ls a[1]! a[2]! a[3]! a[4]!
  if n == ``Lampe.Expr.call then
    let ref ← whnf a[3]!
    let .lit (.strVal name) := ref.getAppArgs[2]! | throwError "unknown call {ref}"
    let short := ((name.splitOn "::").getLast!).dropEnd 1
    let targetFn := Name.str `RLN ("go_" ++ short.toString)
    unless (← getEnv).contains targetFn do throwError "missing plan {targetFn}"
    let head := if name.contains "signal-" then #[c] else #[wd,c]
    return mkAppN (mkConst targetFn) (head ++ (← items ref.appArg!) ++ (← items a[4]!))
  if n == ``Lampe.Expr.ite then
    return mk ``branchP #[a[1]!,a[2]!,← build wd g c ls a[3]!,← build wd g c ls a[4]!]
  if n == ``Lampe.Expr.loop then
    return ← lambdaBoundedTelescope a[5]! 1 fun vs body => do
      let k ← mkLambdaFVars vs (← build wd g c ls body)
      return mk ``loopP #[a[2]!,a[1]!,a[3]!,a[4]!,k]
  if n == ``Lampe.Expr.letIn then
    let lhs ← whnf a[3]!
    let b := a[4]!
    let args := lhs.getAppArgs
    if lhs.isAppOf ``Lampe.Expr.fn then
      let ref := args[3]!
      let rest ← build wd g c ls (mkApp b ref)
      let rt := mkApp (mkConst ``Ctx.R) c
      return ← withLocalDeclD `r rt fun r => do
        let refs ← ls.mapM fun (_,l) => mkAppM ``Slot.ref #[l,r]
        let code := b.replaceFVars (ls.map Prod.fst) refs
        let h ← mkLambdaFVars #[r] (← mkEqRefl (mkApp code ref))
        return mk ``fnP #[args[1]!,args[2]!,a[2]!,ref,← mkLambdaFVars #[r] code,rest,h]
    if lhs.isAppOf ``Lampe.Expr.callBuiltin && args[3]!.isConstOf ``Builtin.ref then
      let t := (← whnf args[2]!).appArg!
      let cc := mkApp2 (mkConst ``push) c t
      let old ← ls.mapM fun (v,l) => do pure (v,← mkAppM ``older #[t,l])
      return ← lambdaBoundedTelescope b 1 fun vs body => do
        let sub ← build wd g cc (old.push (vs[0]!,mkApp2 (mkConst ``top) c t)) body
        return mk ``localP #[a[2]!,t,(← items args[4]!)[0]!,sub]
    let left ← build wd g c ls lhs
    return ← lambdaBoundedTelescope b 1 fun vs body => do
      let k ← mkLambdaFVars vs (← build wd g c ls body)
      return mk ``seqP #[a[1]!,a[2]!,left,k]
  throwError "unsupported {n}"

partial def lookup (d fs : Term) : MetaM Term := do
  let l ← whnf fs
  unless l.isAppOf ``List.cons do throwError "declaration absent {d}"
  let a := l.getAppArgs
  if a[1]! == d then
    return mkApp3 (mkConst ``List.Mem.head [1]) (mkConst ``FunctionDecl) d a[2]!
  return mkApp5 (mkConst ``List.Mem.tail [1]) (mkConst ``FunctionDecl) d a[1]! a[2]! (← lookup d a[2]!)

open Lean.Elab.Tactic in
elab "find_decl" : tactic => liftMetaTactic1 fun goal => do
  let target ← instantiateMVars (← goal.getType)
  let xs := target.getAppArgs
  let d := xs.back!
  let fs := xs[xs.size-2]!
  goal.assign (← lookup d fs)
  return none

open Lean.Elab.Tactic in
elab "assemble " d:ident " with " mem:ident " using " gs:term:max " on " xs:term:max : tactic =>
  withMainContext do
    let goal ← getMainGoal
    let trg ← instantiateMVars (← goal.getType)
    let g := trg.getAppArgs[0]!
    let wd := g.appArg!
    let c := trg.getAppArgs[1]!
    let decl ← elabTerm d none
    let hm ← elabTerm mem none
    let hm := if (← inferType hm).isForall then mkApp hm wd else hm
    let t ← elabTerm (← `(RLN.body $d $gs $xs)) none
    let t ← instantiateMVars t
    let p ← build wd g (mkConst ``RLN.empty) #[] t
    let result := mkAppN (mkConst ``invoke) #[g,c,decl,hm,t.getAppArgs[1]!,t.getAppArgs[2]!,p,← mkEqRefl t]
    goal.assign result
    replaceMainGoal []
end Build
end RLN

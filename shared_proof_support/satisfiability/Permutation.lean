import shared_proof_support.satisfiability.Matrix
import shared_proof_support.satisfiability.Power
open Lampe
namespace RLN
set_option maxHeartbeats 10000000
set_option maxRecDepth 8192
set_option pp.deepTerms false

structure Core (Γ : Env) : Prop where
  config : «poseidon-0.0.0::poseidon::config» ∈ Γ.functions
  perm : «poseidon-0.0.0::poseidon::permute» ∈ Γ.functions
  sbox : «poseidon-0.0.0::poseidon::sigma» ∈ Γ.functions
  mul : «poseidon-0.0.0::poseidon::apply_matrix» ∈ Γ.functions
  pow : «std-1.0.0-beta.14::field::pow_32» ∈ Γ.functions
  bit : «std-1.0.0-beta.14::field::to_le_bits» ∈ Γ.functions

abbrev Mat (w : U 32) := V (.array (.array .field w) w)

def Good (w n x : U 32) (r : U 8)
    (cfg : V («poseidon-0.0.0::poseidon::PoseidonConfig».tp h![w,n,x])) :=
  ∃ (c : Arr n) (m d : Mat w) (s : Arr x),
    cfg = ((w.toNat : Fp p), (8 : U 8), r, (5 : Fp p), c, m, d, s, ())

open Lean Meta Elab Tactic in
/-- Reduce closed indices and round counts by definitional equality, also
when the surrounding configuration contains symbolic arrays. -/
private def reduceBounds (e : Lean.Expr) : MetaM Lean.Expr := do
  Meta.transform e (pre := fun a => do
    if a.isAppOf ``BitVec.toNat then
      if !a.appArg!.isFVar then
        for n in [0,1,2,3,4,5,7,8,56,57,72,81,88,168,285,392] do
          if ← withTransparency .all <| isDefEq a (mkNatLit n) then return .done (mkNatLit n)
      return .done a
    return .continue)

open Lean Meta Elab Tactic in
elab "reduceIndices" : tactic => liftMetaTactic1 fun g => withTransparency .all do
  let mut goal := g
  for d in ← getLCtx do
    if d.type.isAppOf ``LT.lt || d.type.isAppOf ``LE.le then
      let x ← reduceBounds d.type
      if x != d.type then goal ← goal.changeLocalDecl d.fvarId x
  goal.withContext do
    let x ← reduceBounds (← goal.getType)
    return some (← goal.change x)

theorem perm2 {Γ} (lib : Core Γ)
    (cfg : V («poseidon-0.0.0::poseidon::PoseidonConfig».tp h![2,72,168]))
    (ok : Good 2 72 168 56 cfg) (a : Arr 2) :
    Total Γ («poseidon-0.0.0::poseidon::permute».call h![2,72,168] h![cfg,a]) := by
  obtain ⟨c,m,d,s,rfl⟩ := ok
  apply enter _ lib.perm
  repeat' first
    | execStep
    | apply iterateAll
    | exact True.intro
    | decide
    | (intro)
    | refine invoke (sigma lib.sbox 2 _) ?_
    | refine invoke (matrix lib.mul 2 _ _) ?_
    | refine invoke (power lib.pow lib.bit _) ?_
    | apply branch
  all_goals
    simp only [
      BitVec.lt_def, BitVec.le_def, Builtin.CastTp.cast, BitVec.zeroExtend_eq_setWidth, BitVec.toNat_setWidth,
      BitVec.toNat_add, BitVec.toNat_mul, BitVec.toNat_sub] at *
    reduceIndices
    try norm_num only [Nat.reducePow, Nat.reduceMul, Nat.reduceAdd, Nat.reduceSub, Nat.reduceMod] at *
    try simp (disch := omega) only [Nat.mod_eq_of_lt] at *
  all_goals first
    | omega
    | rw [Nat.mod_eq_sub_mod (by omega), Nat.mod_eq_of_lt (by omega)]
      omega

theorem perm3 {Γ} (lib : Core Γ)
    (cfg : V («poseidon-0.0.0::poseidon::PoseidonConfig».tp h![3,81,285]))
    (ok : Good 3 81 285 57 cfg) (a : Arr 3) :
    Total Γ («poseidon-0.0.0::poseidon::permute».call h![3,81,285] h![cfg,a]) := by
  obtain ⟨c,m,d,s,rfl⟩ := ok
  apply enter _ lib.perm
  repeat' first
    | execStep
    | apply iterateAll
    | exact True.intro
    | decide
    | (intro)
    | refine invoke (sigma lib.sbox 3 _) ?_
    | refine invoke (matrix lib.mul 3 _ _) ?_
    | refine invoke (power lib.pow lib.bit _) ?_
    | apply branch
  all_goals
    simp only [
      BitVec.lt_def, BitVec.le_def, Builtin.CastTp.cast, BitVec.zeroExtend_eq_setWidth, BitVec.toNat_setWidth,
      BitVec.toNat_add, BitVec.toNat_mul, BitVec.toNat_sub] at *
    reduceIndices
    try norm_num only [Nat.reducePow, Nat.reduceMul, Nat.reduceAdd, Nat.reduceSub, Nat.reduceMod] at *
    try simp (disch := omega) only [Nat.mod_eq_of_lt] at *
  all_goals first
    | omega
    | rw [Nat.mod_eq_sub_mod (by omega), Nat.mod_eq_of_lt (by omega)]
      omega

theorem perm4 {Γ} (lib : Core Γ)
    (cfg : V («poseidon-0.0.0::poseidon::PoseidonConfig».tp h![4,88,392]))
    (ok : Good 4 88 392 56 cfg) (a : Arr 4) :
    Total Γ («poseidon-0.0.0::poseidon::permute».call h![4,88,392] h![cfg,a]) := by
  obtain ⟨c,m,d,s,rfl⟩ := ok
  apply enter _ lib.perm
  repeat' first
    | execStep
    | apply iterateAll
    | exact True.intro
    | decide
    | (intro)
    | refine invoke (sigma lib.sbox 4 _) ?_
    | refine invoke (matrix lib.mul 4 _ _) ?_
    | refine invoke (power lib.pow lib.bit _) ?_
    | apply branch
  all_goals
    simp only [
      BitVec.lt_def, BitVec.le_def, Builtin.CastTp.cast, BitVec.zeroExtend_eq_setWidth, BitVec.toNat_setWidth,
      BitVec.toNat_add, BitVec.toNat_mul, BitVec.toNat_sub] at *
    reduceIndices
    try norm_num only [Nat.reducePow, Nat.reduceMul, Nat.reduceAdd, Nat.reduceSub, Nat.reduceMod] at *
    try simp (disch := omega) only [Nat.mod_eq_of_lt] at *
  all_goals first
    | omega
    | rw [Nat.mod_eq_sub_mod (by omega), Nat.mod_eq_of_lt (by omega)]
      omega
end RLN

import shared_proof_support.satisfiability.Permutation
import «poseidon-0.0.0».Extracted.Poseidon.Bn254.Consts
open Lampe
namespace RLN
set_option maxHeartbeats 0
set_option maxRecDepth 65536
set_option pp.deepTerms false

theorem exponent {Γ} (ma : «poseidon-0.0.0::poseidon::bn254::consts::alpha» ∈ Γ.functions) :
    Total Γ («poseidon-0.0.0::poseidon::bn254::consts::alpha».call h![] h![])
      (fun a => a = (5 : Fp p)) := by
  apply enter _ ma
  apply litF
  rfl
theorem arrayStep {Γ : Env} {ts} {vs : M ts} {t : Tp} {n : U 32}
    {ats : List Tp} {xs : HList V ats} {k : M ts → V (.array t n) → Prop}
    (eq : ats = List.replicate n.toNat t) (h : k vs (HList.toVec xs eq)) :
    Run Γ vs (fun _ => .callBuiltin ats (.array t n) Builtin.mkArray xs) k := by
  subst ats
  exact mkArrayStep h

theorem config2 {Γ} (lib : Core Γ)
    (c : Arr 72) (m d : Mat 2) (s : Arr 168) :
    Total Γ («poseidon-0.0.0::poseidon::config».call h![2,72,168]
      h![2,8,56,5,c,m,d,s]) (Good 2 72 168 56) := by
  apply enter _ lib.config
  repeat' first
    | execStep
    | decide
    | exact ⟨c,m,d,s,rfl⟩

theorem constants2 {Γ} (lib : Core Γ)
    (mem : «poseidon-0.0.0::poseidon::bn254::consts::x5_2_config» ∈ Γ.functions)
    (ma : «poseidon-0.0.0::poseidon::bn254::consts::alpha» ∈ Γ.functions) :
    Total Γ («poseidon-0.0.0::poseidon::bn254::consts::x5_2_config».call h![] h![])
      (Good 2 72 168 56) := by
  apply enter _ mem
  repeat execStep
  refine invoke (exponent ma) ?_
  rintro _ rfl
  repeat first | execStep | refine arrayStep rfl ?_
  refine invoke (config2 lib _ _ _ _) ?_
  exact fun _ h => h
end RLN

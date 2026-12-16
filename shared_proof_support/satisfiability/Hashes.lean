import shared_proof_support.satisfiability.Constants4
import «poseidon-0.0.0».Extracted
open Lampe
namespace RLN
set_option maxHeartbeats 4000000
set_option maxRecDepth 8192

structure Library (Γ : Env) : Prop extends Core Γ where
  alpha : «poseidon-0.0.0::poseidon::bn254::consts::alpha» ∈ Γ.functions
  c2 : «poseidon-0.0.0::poseidon::bn254::consts::x5_2_config» ∈ Γ.functions
  p2 : «poseidon-0.0.0::poseidon::bn254::perm::x5_2» ∈ Γ.functions
  h1 : «poseidon-0.0.0::poseidon::bn254::hash_1» ∈ Γ.functions
  c3 : «poseidon-0.0.0::poseidon::bn254::consts::x5_3_config» ∈ Γ.functions
  p3 : «poseidon-0.0.0::poseidon::bn254::perm::x5_3» ∈ Γ.functions
  h2 : «poseidon-0.0.0::poseidon::bn254::hash_2» ∈ Γ.functions
  c4 : «poseidon-0.0.0::poseidon::bn254::consts::x5_4_config» ∈ Γ.functions
  p4 : «poseidon-0.0.0::poseidon::bn254::perm::x5_4» ∈ Γ.functions
  h3 : «poseidon-0.0.0::poseidon::bn254::hash_3» ∈ Γ.functions

theorem included {Γ : Env} (h : «poseidon-0.0.0».env.functions ⊆ Γ.functions) :
    Library Γ := by
  have sub : «poseidon-0.0.0».env.functions ⊆ Γ.functions :=
    h
  have st : «std-1.0.0-beta.14».env.functions ⊆ Γ.functions :=
    fun _ ha => sub (List.mem_append_right _ ha)
  have fields : «std-1.0.0-beta.14».Field.Mod.env.functions ⊆ Γ.functions := by
    intro f hf
    apply st
    simp only [«std-1.0.0-beta.14».env, Env.functions_append, List.mem_append]
    repeat first | exact Or.inr hf | apply Or.inl
  have base : Core Γ := by
    constructor
    all_goals
      first
      | (apply fields; (repeat first | exact List.Mem.head _ | apply List.Mem.tail); done)
      | (apply sub
         simp only [«poseidon-0.0.0».env, Env.functions_append, List.mem_append]
         left; left; left; right
         repeat first | exact List.Mem.head _ | apply List.Mem.tail)
  refine ⟨base,?_,?_,?_,?_,?_,?_,?_,?_,?_,?_⟩
  all_goals
    apply sub
    simp only [«poseidon-0.0.0».env, Env.functions_append, List.mem_append]
    left; left; left; left
    first
    | (right; (repeat first | exact List.Mem.head _ | apply List.Mem.tail); done)
    | (left; right; (repeat first | exact List.Mem.head _ | apply List.Mem.tail); done)
    | (left; left; right; repeat first | exact List.Mem.head _ | apply List.Mem.tail)

theorem wrapper2 {Γ} (lib : Library Γ) (a : Arr 2) :
    Total Γ («poseidon-0.0.0::poseidon::bn254::perm::x5_2».call h![] h![a]) := by
  apply enter _ lib.p2
  repeat execStep
  refine invoke (constants2 lib.toCore lib.c2 lib.alpha) ?_
  intro cfg ok
  repeat execStep
  refine invoke (perm2 lib.toCore cfg ok _) ?_
  execute

theorem hash1 {Γ} (lib : Library Γ) (a : Arr 1) :
    Total Γ («poseidon-0.0.0::poseidon::bn254::hash_1».call h![] h![a]) := by
  apply enter _ lib.h1
  repeat' first
    | execStep
    | apply iterateAll
    | refine invoke (wrapper2 lib _) ?_
    | exact True.intro
    | decide
    | (intro)
  all_goals
    rename_i i lo hi v
    change i.toNat < 1 at hi
    first
    | change i.toNat < 1; exact hi
    | change i.toNat + 1 < 2 ^ 32; omega
    | change (i + 1).toNat < 2
      rw [BitVec.toNat_add]
      change (i.toNat + 1) % 2^32 < 2
      omega

theorem wrapper3 {Γ} (lib : Library Γ) (a : Arr 3) :
    Total Γ («poseidon-0.0.0::poseidon::bn254::perm::x5_3».call h![] h![a]) := by
  apply enter _ lib.p3
  repeat execStep
  refine invoke (constants3 lib.toCore lib.c3 lib.alpha) ?_
  intro cfg ok
  repeat execStep
  refine invoke (perm3 lib.toCore cfg ok _) ?_
  execute

theorem hash2 {Γ} (lib : Library Γ) (a : Arr 2) :
    Total Γ («poseidon-0.0.0::poseidon::bn254::hash_2».call h![] h![a]) := by
  apply enter _ lib.h2
  repeat' first
    | execStep
    | apply iterateAll
    | refine invoke (wrapper3 lib _) ?_
    | exact True.intro
    | decide
    | (intro)
  all_goals
    rename_i i lo hi v
    change i.toNat < 2 at hi
    first
    | change i.toNat < 2; exact hi
    | change i.toNat + 1 < 2 ^ 32; omega
    | change (i + 1).toNat < 3
      rw [BitVec.toNat_add]
      change (i.toNat + 1) % 2^32 < 3
      omega

theorem wrapper4 {Γ} (lib : Library Γ) (a : Arr 4) :
    Total Γ («poseidon-0.0.0::poseidon::bn254::perm::x5_4».call h![] h![a]) := by
  apply enter _ lib.p4
  repeat execStep
  refine invoke (constants4 lib.toCore lib.c4 lib.alpha) ?_
  intro cfg ok
  repeat execStep
  refine invoke (perm4 lib.toCore cfg ok _) ?_
  execute

theorem hash3 {Γ} (lib : Library Γ) (a : Arr 3) :
    Total Γ («poseidon-0.0.0::poseidon::bn254::hash_3».call h![] h![a]) := by
  apply enter _ lib.h3
  repeat' first
    | execStep
    | apply iterateAll
    | refine invoke (wrapper4 lib _) ?_
    | exact True.intro
    | decide
    | (intro)
  all_goals
    rename_i i lo hi v
    change i.toNat < 3 at hi
    first
    | change i.toNat < 3; exact hi
    | change i.toNat + 1 < 2 ^ 32; omega
    | change (i + 1).toNat < 4
      rw [BitVec.toNat_add]
      change (i.toNat + 1) % 2^32 < 4
      omega
end RLN

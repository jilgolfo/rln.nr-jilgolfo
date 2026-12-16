import shared_proof_support.satisfiability.Rules
import «std-1.0.0-beta.14».Extracted.Field.Mod
open Lampe
namespace RLN
set_option maxHeartbeats 2000000
set_option maxRecDepth 8192

theorem yes {Γ : Env} {t ts} {vs : M ts} {k : M ts → V t → Prop}
    {x y : A ts → E t} (h : Run Γ vs x k) :
    Run Γ vs (fun a => .ite true (x a) (y a)) k :=
  branch (fun _ => h) (by simp)

theorem no {Γ : Env} {t ts} {vs : M ts} {k : M ts → V t → Prop}
    {x y : A ts → E t} (h : Run Γ vs y k) :
    Run Γ vs (fun a => .ite false (x a) (y a)) k :=
  branch (by simp) (fun _ => h)

def five : V (.array (.u 1) 32) :=
  ⟨1 :: 0 :: 1 :: List.replicate 29 0, by decide⟩

theorem toLeBitsStep {Γ : Env} {ts} {vs : M ts}
    {k : M ts → V (.array (.u 1) 32) → Prop} (h : k vs five) :
    Run Γ vs (fun _ => .callBuiltin [.field] (.array (.u 1) 32) Builtin.toLeBits
      h![(5 : Fp p)]) k := by
  refine pureStep ?_ h
  intro s
  apply Omni.callBuiltin
  apply Builtin.genericOmni.ok (a := (32 : U 32)) (val := five)
  · rfl
  · rfl

theorem modulusLength {Γ : Env} {ts} {vs : M ts} {k : M ts → U 32 → Prop}
    (h : k vs 254) :
    Run Γ vs (fun _ => .callBuiltin [.vector (.u 1)] (.u 32) Builtin.arrayLen
      h![(RadixVec.toDigitsLE' 2 p.natVal).map BitVec.ofFin]) k := by
  have len : ((RadixVec.toDigitsLE' 2 p.natVal).map BitVec.ofFin : List (BitVec 1)).length = 254 := by
    rw [List.length_map, RadixVec.toDigitsLE', List.length_reverse, RadixVec.toDigitsBE',
      List.Vector.toList_length]
    decide
  apply vectorLenStep (g := by rw [len]; decide)
  convert h using 1

theorem bits {Γ} (mem : «std-1.0.0-beta.14::field::to_le_bits» ∈ Γ.functions) :
    Total Γ («std-1.0.0-beta.14::field::to_le_bits».call h![32] h![5]) := by
  apply enter _ mem
  repeat execStep
  apply yes
  repeat first | apply modulusLength | execStep | rfl
  apply iterateInv (fun v => v = (true, ()))
  · rfl
  · rintro i _ _ _ rfl
    apply RLN.bind
    refine read1 (t := .bool) (ts := []) (vs := (true, ())) ?_
    repeat first | execStep | apply no | rfl
  · rintro _ rfl
    apply RLN.bind
    refine read1 (t := .bool) (ts := []) (vs := (true, ())) ?_
    repeat first | execStep | rfl | exact True.intro

theorem power {Γ} (mem : «std-1.0.0-beta.14::field::pow_32» ∈ Γ.functions)
    (mb : «std-1.0.0-beta.14::field::to_le_bits» ∈ Γ.functions) (x : Fp p) :
    Total Γ («std-1.0.0-beta.14::field::pow_32».call h![] h![x,5]) := by
  apply enter _ mem
  repeat execStep
  apply invoke (bits mb)
  execute
  all_goals
    rename_i i lo hi v
    change (1 : U 32) ≤ i at lo
    change i < (33 : U 32) at hi
    change 1 ≤ i.toNat at lo
    change i.toNat < 33 at hi
    first
    | change i.toNat ≤ 32; omega
    | change ((32 : U 32) - i).toNat < 32
      rw [BitVec.toNat_sub]
      change (2^32 - i.toNat + 32) % 2^32 < 32
      omega
end RLN

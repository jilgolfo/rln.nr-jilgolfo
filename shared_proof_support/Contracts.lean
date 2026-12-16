import shared_proof_support.Observation
open Lampe
namespace RLN
abbrev F := Fp p
abbrev one (x : F) : Arr 1 := ⟨[x],rfl⟩
abbrev two (x y : F) : Arr 2 := ⟨[x,y],rfl⟩
abbrev three (x y z : F) : Arr 3 := ⟨[x,y,z],rfl⟩

/-- Independently supplied field functions of §3.2. The primitive contracts
below are hypotheses about the generated library, for arbitrary inputs and heaps. -/
structure Digests where
  h₁ : Arr 1 → F
  h₂ : Arr 2 → F
  h₃ : Arr 3 → F

def Contract1 (Γ : Env) (H : Arr 1 → F) :=
  ∀ s a, Ensures Γ s («poseidon-0.0.0::poseidon::bn254::hash_1».call h![] h![a])
    (fun z x => x = H a ∧ Frame [] s z)

structure Contracts (Γ : Env) (H : Digests) : Prop where
  single : Contract1 Γ H.h₁
  pair : ∀ s a, Ensures Γ s («poseidon-0.0.0::poseidon::bn254::hash_2».call h![] h![a])
    (fun z x => x = H.h₂ a ∧ Frame [] s z)
  triple : ∀ s a, Ensures Γ s («poseidon-0.0.0::poseidon::bn254::hash_3».call h![] h![a])
    (fun z x => x = H.h₃ a ∧ Frame [] s z)

theorem strengthen {Γ s t} {e : E t} {P k : S → V t → Prop}
    (h : Ensures Γ s e P) (next : ∀ z x, P z x → k z x) :
    Ensures Γ s e k := by
  intro Q run
  rcases h Q run with bad | ⟨z,x,hx,hr⟩
  · exact .inl bad
  · exact .inr ⟨z,x,next z x hx,hr⟩

theorem hashStep {Γ s} {e : E .field} {v : F} {k : S → F → Prop}
    (h : Ensures Γ s e (fun z x => x = v ∧ Frame [] s z))
    (next : ∀ z, Frame [] s z → k z v) : Ensures Γ s e k :=
  strengthen h (by rintro z _ ⟨rfl,hz⟩; exact next _ hz)

theorem conclude {Γ s t} {e : E t} {P : V t → Prop} {out : V t}
    (h : Ensures Γ s e (fun _ x => P x))
    (run : Omni p Γ s e (fun r => ∃ z, r = some (z,out))) : P out := by
  rcases h _ run with ⟨_,bad⟩ | ⟨_,_,hx,_,he⟩
  · cases bad
  · cases he
    exact hx
end RLN

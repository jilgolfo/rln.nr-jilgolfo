import crates.signal.proofs.property_4.Binding
open Lampe
namespace RLN.Signal

def Realizes {t : Tp} (e : E t) (v : V t) :=
  Total env e (fun x => x = v)

theorem realize {t : Tp} {e : E t} {v : V t} (existsRun : Total env e)
    (value : Ensures env ∅ e (fun _ x => x = v)) : Realizes e v := by
  obtain ⟨w,x,_,run⟩ := existsRun
  have eq : x = v := by
    apply conclude (P := fun y => y = v) value
    apply (run () ∅ trivial).consequence
    rintro r ⟨z,hr,_⟩
    exact ⟨z,hr⟩
  exact .ok w x eq run

variable {H : Digests}
theorem realizeOne (hash : Contracts env H) (x : F) :
    Realizes («poseidon-0.0.0::poseidon::bn254::hash_1».call h![] h![one x])
      (H.h₁ (one x)) :=
  realize (hash1 library _) (strengthen (hash.single _ _) (fun _ _ h => h.1))

theorem realizeTwo (hash : Contracts env H) (xs : Arr 2) :
    Realizes («poseidon-0.0.0::poseidon::bn254::hash_2».call h![] h![xs]) (H.h₂ xs) :=
  realize (hash2 library _) (strengthen (hash.pair _ _) (fun _ _ h => h.1))

theorem realizeSlope (hash : Contracts env H) (a : Inputs) :
    Realizes («poseidon-0.0.0::poseidon::bn254::hash_3».call h![] h![three a.secret a.ext a.id])
      (slope H a) :=
  realize (hash3 library _) (strengthen (hash.triple _ _) (fun _ _ h => h.1))

def Node (H : Digests) (a : Inputs) (i : Fin 16) :=
  let v := path H a.dirs a.siblings (leaf H a) i.val
  let y := a.siblings.get i
  if a.dirs.get i = 1 then two y v else two v y

theorem nodeStep (hash : Contracts env H) (a : Inputs) (i : Fin 16) :
    Realizes («poseidon-0.0.0::poseidon::bn254::hash_2».call h![] h![Node H a i])
      (path H a.dirs a.siblings (leaf H a) (i.val+1)) := by
  rw [path, dif_pos i.isLt]
  exact realizeTwo hash _

theorem realizeRoot (hash : Contracts env H) (a : Inputs) :
    Realizes («signal-0.0.0::utils::compute_merkle_root».call h![]
      h![leaf H a,a.dirs,a.siblings]) (root H a) := by
  apply realize (merkle _ _ _)
  apply rootValue hash
  exact fun _ => rfl
end RLN.Signal

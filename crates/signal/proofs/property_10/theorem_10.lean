import crates.signal.proofs.property_10.Construction
open Lampe
namespace RLN.Signal

/-- Q3.1 completeness. Compose the leaf digests, all sixteen ordered
node calls and the actual helper. Each call realizes its value on any
initial heap under the primitive contracts. The assigned root is retained. -/
theorem buildPath {H : Digests} (hash : Contracts env H)
    {a : Inputs} {o} (ok : Ideal H a o) :
    Realizes («poseidon-0.0.0::poseidon::bn254::hash_1».call h![] h![one a.secret])
      (H.h₁ (one a.secret)) ∧
    Realizes («poseidon-0.0.0::poseidon::bn254::hash_2».call h![]
      h![two (H.h₁ (one a.secret)) a.limit]) (leaf H a) ∧
    (∀ i : Fin 16, Realizes («poseidon-0.0.0::poseidon::bn254::hash_2».call h![]
      h![Node H a i]) (path H a.dirs a.siblings (leaf H a) (i.val+1))) ∧
    Realizes («signal-0.0.0::utils::compute_merkle_root».call h![]
      h![leaf H a,a.dirs,a.siblings]) (root H a) ∧ o.2.1 = root H a :=
  ⟨realizeOne hash _, realizeTwo hash _, nodeStep hash a, realizeRoot hash a,
    congrArg (fun z : Output => z.2.1) ok.2.2.2⟩
end RLN.Signal

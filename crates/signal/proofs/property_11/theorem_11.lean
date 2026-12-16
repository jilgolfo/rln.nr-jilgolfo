import crates.signal.proofs.property_10.Construction
open Lampe
namespace RLN.Signal

/-- Q4.1 completeness. Realize the slope on any heap for the original
secret, external nullifier and counter. Project the prescribed share. -/
theorem buildShare {H : Digests} (hash : Contracts env H)
    {a : Inputs} {o} (ok : Ideal H a o) :
    Realizes («poseidon-0.0.0::poseidon::bn254::hash_3».call h![] h![three a.secret a.ext a.id])
      (slope H a) ∧ o.1 = a.secret + slope H a * a.x :=
  ⟨realizeSlope hash _, congrArg (fun z : Output => z.1) ok.2.2.2⟩
end RLN.Signal

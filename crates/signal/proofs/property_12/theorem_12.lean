import crates.signal.proofs.property_10.Construction
open Lampe
namespace RLN.Signal

/-- Q5.1 completeness. Feed the slope from Q4 to the one-input call.
The assigned nullifier equals that return under the primitive contract. -/
theorem buildNullifier {H : Digests} (hash : Contracts env H)
    {a : Inputs} {o} (ok : Ideal H a o) :
    Realizes («poseidon-0.0.0::poseidon::bn254::hash_1».call h![] h![one (slope H a)])
      (H.h₁ (one (slope H a))) ∧ o.2.2.1 = H.h₁ (one (slope H a)) :=
  ⟨realizeOne hash _, congrArg (fun z : Output => z.2.2.1) ok.2.2.2⟩
end RLN.Signal

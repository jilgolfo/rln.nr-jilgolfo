import crates.signal.proofs.property_4.Binding
open Lampe
namespace RLN.Signal

/-- P5.1 soundness. For any supplied fields a and accepted public output o,
the nullifier is the one-input digest of the same slope.
Project the entry binding proved by inversion under the hash contracts. -/
theorem nullifier {H : Digests} (hash : Contracts env H)
    {a : Inputs} {o : Output} (run : R a o) : o.2.2.1 = H.h₁ (one (slope H a)) :=
  congrArg (fun z : Output => z.2.2.1) (observed hash run).2
end RLN.Signal

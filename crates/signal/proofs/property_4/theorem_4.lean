import crates.signal.proofs.property_4.Binding
open Lampe
namespace RLN.Signal

/-- P3.1 soundness. For any supplied fields a and accepted public output o,
the root is the full fold of the rate commitment.
Project the entry binding proved by inversion under the hash contracts. -/
theorem membership {H : Digests} (hash : Contracts env H)
    {a : Inputs} {o : Output} (run : R a o) : o.2.1 = root H a :=
  congrArg (fun z : Output => z.2.1) (observed hash run).2
end RLN.Signal

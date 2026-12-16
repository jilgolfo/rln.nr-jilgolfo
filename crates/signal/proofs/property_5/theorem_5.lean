import crates.signal.proofs.property_4.Binding
open Lampe
namespace RLN.Signal

/-- P4.1 soundness. For any supplied fields a and accepted public output o,
the share uses the original ID in the slope.
Project the entry binding proved by inversion under the hash contracts. -/
theorem share {H : Digests} (hash : Contracts env H)
    {a : Inputs} {o : Output} (run : R a o) : o.1 = a.secret + slope H a * a.x :=
  congrArg (fun z : Output => z.1) (observed hash run).2
end RLN.Signal

# Trust boundary for signal satisfiability

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

Build v001. There is a public assignment and a private witness for which the patched generated main call succeeds on BN254. Public assignments are the signal field, external nullifier and returned triple. The private assignments are the secret, limit, message ID, 16 siblings and 16 direction fields. The agent review chose zero for every input except the limit, which is one. The typed comparison is zero below one. The output is supplied by the Lean execution proof. No public or private value was prescribed.

## Case analysis

Lean proved existence of a successful run. No fixed assignment was required.

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| The ABI admits a successful return | proved | [Existence](theorem.lean) | [Main](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L41) | not needed |
| All 16 Merkle levels and the unsigned comparison | proved | [Helper calls](Signal.lean#L11-L35) | [Path and casts](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L5-L24) | not needed |
| The hash calls complete including all round bounds | proved | [Calls](../../../../shared_proof_support/satisfiability/Hashes.lean) · [Permutation](../../../../shared_proof_support/satisfiability/Permutation.lean) | [Hash calls](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L41) | not needed |
| The bit decomposition used by the fifth power is available | proved | [Five and the modulus check](../../../../shared_proof_support/satisfiability/Power.lean#L19-L60) | [Partial rounds](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/mod.nr#L73-L96) | not needed |

The proof uses the actual generated constant arrays. The [allocation rule](../../../../shared_proof_support/satisfiability/Execution.lean#L73-L95) preserves live values and quantifies over all fresh addresses. The [loop rule](../../../../shared_proof_support/satisfiability/Mutable.lean#L15-L51) decreases the remaining iteration count. No external trace or numerical output is assumed.

### Checked evidence

[`RLN.Signal.satisfiable`](theorem.lean#L14) has no hypotheses. The [entry proof](Signal.lean#L37) uses the generated environment and empty generics. Starting from the empty state, the [return condition](../../../../shared_proof_support/satisfiability/Execution.lean#L122-L127) requires success with one assigned output for every fresh address choice. Each final heap is internal.

## Circuit trust boundary

- **Protocol use** · [unresolved]

  The application must check the returned root against its authorized membership set and validate the public signal and epoch context before relying on this execution. No application verifier was selected.

<details>
<summary>Compiler assumptions</summary>

- **Compiled decision procedures** · [unresolved]

  The exact theorem imports 46 [BN254 certificate decisions](../../../../shared_proof_support/BN254.md) via the field and 102 [ECDSA decisions](../../../../shared_proof_support/ENVIRONMENT.md) via the generated environment. The [kernel check](../../../../shared_proof_support/helper/global/check.py) matched all 151 dependencies including the three standard assumptions below.

- **Source and backend correspondence** · [unresolved]

  The [extraction report](../../transpile_lampe/TRUSTBOUNDARY.md) and [Poseidon report](../../../../external/poseidon/transpile_lampe/TRUSTBOUNDARY.md) describe the source arguments. The original source cannot resolve the legacy standard library import with pinned Noir. No original Noir witness comparison was available. Transfer requires the frontend and backend to preserve the patched ABI, constraints and successful executions, including the discarded unit hints. The theorem covers Lampe execution only.

</details>

<details>
<summary>Lean standard assumptions</summary>

The standard assumptions for the inspected declarations and environment follow. The following paths start at [the array construction in main](../../transpile_lampe/signal-0.0.0/Extracted/Main.lean#L13).

- `propext` · [resolved] The `mkArray` rule uses `Lampe.Builtin.newGenericPureBuiltin._proof_1`, whose simplification uses `eq_true`. [Array.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Array.lean#L83-L86) · [Basic.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Basic.lean#L144-L156)
- `Quot.sound` · [resolved] `Expr.callBuiltin` carries a frame rule using `Finmap.Disjoint`. Membership uses multiset keys and `Multiset.map._proof_1`. [Builtin frame](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Basic.lean#L55-L71)
- `Classical.choice` · [resolved] `mkArray` calls `HList.toVec` and `HList.toList`. Their length argument uses `List.replicate_cons` and classical decidability through the order lemmas in its proof. [Array.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Array.lean#L83-L86) · [Basic.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Basic.lean#L7-L44)

</details>

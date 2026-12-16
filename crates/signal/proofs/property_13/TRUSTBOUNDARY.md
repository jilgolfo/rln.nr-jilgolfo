# Trust boundary for signal Q-shared.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

Build v001. For every ABI assignment, completeness requires $`S(x,w)\Rightarrow R(x,w)`$.

## Case analysis

**Verified under the stated Poseidon contract.** Every ideal assignment admits one successful call with exactly its assigned share, root and nullifier. The entry proof sequences [the guard](../property_8/theorem_8.lean), [path](../property_10/theorem_10.lean), [share](../property_11/theorem_11.lean) and [nullifier](../property_12/theorem_12.lean) with actual intermediate states. The [selector proof](../property_9/theorem_9.lean) identifies each index on binary paths.

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Every ideal assignment admits one successful call with exactly its assigned share, root and nullifier. | proved | [`RLN.Signal.complete`](theorem_13.lean#L12) | [Main](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L42) | not needed |

### Checked evidence

[Original entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L42) · [Generated main](../../transpile_lampe/signal-0.0.0/Extracted/Main.lean#L12)

[`RLN.Signal.complete`](theorem_13.lean#L12) · The starting assignment satisfies the original ideal clauses. The construction keeps its inputs fixed.

## Circuit trust boundary

- **[`RLN.Contracts`](../../../../shared_proof_support/Contracts.lean#L16-L25)** · [unresolved]

  The library must implement [§3.2](../../specification/SPECIFICATION.md#32-poseidon) for all three arities. For each heap and vector, an [Omni postcondition excluding failure](../../../../shared_proof_support/Observation.lean#L5-L9) must hold for a return with the specified value and preserved caller cells. The [primitive definition](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/bn254.nr#L16-L45) and [round schedule](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/mod.nr#L49-L125) motivate this contract. The [successful calls](../../../../shared_proof_support/satisfiability/Hashes.lean) do not prove the mathematical correspondence. This is a Lean hypothesis, absent from the kernel axiom list. Without it, this proof does not identify the digest values.

The [protocol checks](../../specification/SPECIFICATION.md#12-external-verification-requirements) are outside this result. The application must authenticate the root and context before acting on the public data.

<details>
<summary>Compiler assumptions</summary>

- **Compiled decision procedures** · [unresolved]

  The kernel inventory of the linked proof includes 46 [BN254 certificate decisions](../../../../shared_proof_support/BN254.md) via the field and 102 [ECDSA decisions](../../../../shared_proof_support/ENVIRONMENT.md) via the generated environment. The [kernel check](../../../../shared_proof_support/helper/global/check.py) matched all 151 dependencies including the three standard assumptions below.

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

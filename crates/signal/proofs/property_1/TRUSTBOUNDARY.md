# Trust boundary for signal P1.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

Build v001. Counter order must hold for every accepted assignment. $`R(x,w)\Rightarrow [j]\lt[L]`$

## Case analysis

**S1 · The ID need not be below the limit**

The ID can equal 2³² with limit one. Order follows for a representable ID under the hash contracts.

**The ID need not be below the limit.** ID 2³² and limit one pass the comparison. The same low word can accompany a different field input to the slope hash. The ID is zero after conversion. The limit fits and every direction is binary.

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| [j] < [L] | not in the circuit | [Accepted violation](theorem_1.lean#L9) | [Helper](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L19-L24) | none found |
| Successful generated main call | proved | [Execution](theorem_1.lean#L9) | [Entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L42) | not needed |

Both [original helpers](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L5-L24) receive unbounded field values from [main](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L41). The [staged helper](../../patches/src/utils_patch.nr) changes the import and widens the index after the Boolean comparison. It preserves the direction test and both casts. The [generated operations](../../transpile_lampe/signal-0.0.0/Extracted/Utils.lean) check the derived values. No additional check in the entry restores the original domain.

The [shared hash adaptation](../../../../external/poseidon/transpile_lampe/TRUSTBOUNDARY.md) preserves the input bindings. The [runtime cache patch](../../../../shared_proof_support/helper/global/nargo-cache.diff) selects a filesystem path. Neither introduces the missing guard. This refutation is at assignment scope in the patched Lampe model. The protocol may independently reject the public data.

The original ID is below the limit if the ID fits 32 bits. [Conditional result](../property_4/Residual.lean#L7)

### Checked evidence

[Original entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L42) · [Generated main](../../transpile_lampe/signal-0.0.0/Extracted/Main.lean#L12)

[`RLN.Signal.counterOrder`](theorem_1.lean#L9) has no hypotheses. It exhibits a successful entry call with an assigned public result and a violation on the original supplied input.

## Circuit trust boundary

- **Poseidon contract for the retained guarantee** · [unresolved]

  The [hash hypothesis](../../../../shared_proof_support/Contracts.lean#L16-L25) requires each successful library result to agree with [§3.2](../../specification/SPECIFICATION.md#32-poseidon) while preserving caller values. Only the retained guarantee uses this hypothesis. The accepted violation is unconditional.

- **Use outside the entry** · [unresolved]

  A verifier cannot inspect these private fields. External root checks alone give no proof of their encoding. [Integration requirements](../../specification/SPECIFICATION.md#12-external-verification-requirements)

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

# Trust boundary for withdraw P1.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

Build v001. Recipient encoding must hold for every accepted assignment. $`R(x,w)\Rightarrow [A]\lt2^{160}`$

## Case analysis

**W1 · The recipient field need not fit 160 bits**

The public field 2¹⁶⁰ is accepted despite the canonical-address interpretation.

**The recipient field need not fit 160 bits.** The public address 2¹⁶⁰ is accepted. The field can fall outside the canonical Ethereum address space. The commitment call takes only the secret. Its output is bound to the returned field.

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| [A] < 2¹⁶⁰ | not in the circuit | [Accepted violation](theorem_1.lean#L9) | [Main](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) | none found |
| Successful generated main call | proved | [Execution](theorem_1.lean#L9) | [Entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) | not needed |

The [original entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8), [staged source](../../patches/src/main_patch.nr) and [generated body](../../transpile_lampe/withdraw-0.0.0/Extracted/Main.lean#L10-L12) all omit the address from the hash. D2 is the agent’s canonical encoding decision. The owner specifies a field denoting an Ethereum recipient. Confirm which component must enforce canonical encoding. No transfer or recipient-substitution claim follows from this example.

The [shared hash adaptation](../../../../external/poseidon/transpile_lampe/TRUSTBOUNDARY.md) preserves the input bindings. The [runtime cache patch](../../../../shared_proof_support/helper/global/nargo-cache.diff) selects a filesystem path. Neither introduces the missing guard. This refutation is at assignment scope in the patched Lampe model. The protocol may independently reject the public data.

No recipient restriction follows. Every address field admits a successful return. [All addresses](Assignments.lean#L9)

### Checked evidence

[Original entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) · [Generated main](../../transpile_lampe/withdraw-0.0.0/Extracted/Main.lean#L10)

[`RLN.Withdraw.recipient`](theorem_1.lean#L9) has no hypotheses. It exhibits a successful entry call with an assigned public result and a violation on the original supplied input.

## Circuit trust boundary

- **Use outside the entry** · [unresolved]

  The verifier can reject a noncanonical public recipient before payment. No implementation was selected for review. [Integration requirements](../../specification/SPECIFICATION.md#12-external-verification-requirements)

<details>
<summary>Compiler assumptions</summary>

- **Compiled decision procedures** · [unresolved]

  The kernel inventory of the linked proof includes 46 [BN254 certificate decisions](../../../../shared_proof_support/BN254.md) via the field and 102 [ECDSA decisions](../../../../shared_proof_support/ENVIRONMENT.md) via the generated environment. The [kernel check](../../../../shared_proof_support/helper/global/check.py) matched all 151 dependencies including the three standard assumptions below.

- **Source and backend correspondence** · [unresolved]

  The [extraction report](../../transpile_lampe/TRUSTBOUNDARY.md) and [Poseidon report](../../../../external/poseidon/transpile_lampe/TRUSTBOUNDARY.md) describe the source arguments. The original source cannot resolve the legacy standard library import with pinned Noir. No original Noir witness comparison was available. Transfer requires the frontend and backend to preserve the patched ABI, constraints and successful executions, including the discarded unit hints. The theorem covers Lampe execution only.

</details>

<details>
<summary>Lean standard assumptions</summary>

The standard assumptions for the inspected declarations and environment follow. The following paths start at [the array construction in main](../../transpile_lampe/withdraw-0.0.0/Extracted/Main.lean#L11).

- `propext` · [resolved] The `mkArray` rule uses `Lampe.Builtin.newGenericPureBuiltin._proof_1`, whose simplification uses `eq_true`. [Array.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Array.lean#L83-L86) · [Basic.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Basic.lean#L144-L156)
- `Quot.sound` · [resolved] `Expr.callBuiltin` carries a frame rule using `Finmap.Disjoint`. Membership uses multiset keys and `Multiset.map._proof_1`. [Builtin frame](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Basic.lean#L55-L71)
- `Classical.choice` · [resolved] `mkArray` calls `HList.toVec` and `HList.toList`. Their length argument uses `List.replicate_cons` and classical decidability through the order lemmas in its proof. [Array.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Array.lean#L83-L86) · [Basic.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Basic.lean#L7-L44)

</details>

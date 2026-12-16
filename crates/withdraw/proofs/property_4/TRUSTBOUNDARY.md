# Trust boundary for withdraw Q1.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

Build v001. For every ABI assignment, completeness requires $`S(x,w)\Rightarrow \exists t,\ A_t=A,\ [A_t]\lt2^{160}`$.

## Case analysis

**Verified.** Every valid recipient can be supplied unchanged with the assigned secret. The proof retains the same field and obtains [entry success](../property_1/Assignments.lean#L9) with an existential output. Q2.1 identifies that output.

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Every valid recipient can be supplied unchanged with the assigned secret. | proved | [`RLN.Withdraw.addressInput`](theorem_4.lean#L7) | [Main](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) | not needed |

### Checked evidence

[Original entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) · [Generated main](../../transpile_lampe/withdraw-0.0.0/Extracted/Main.lean#L10)

[`RLN.Withdraw.addressInput`](theorem_4.lean#L7) · The starting assignment satisfies the original ideal clauses. The construction keeps its inputs fixed.

## Circuit trust boundary

The [protocol checks](../../specification/SPECIFICATION.md#12-external-verification-requirements) are outside this result. The application must bind the recipient and check registration before acting on the public data.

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

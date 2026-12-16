# Trust boundary for withdraw P-shared.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

Build v001. For every ABI assignment, soundness requires $`R(x,w)\Rightarrow S(x,w)`$.

## Case analysis

**Full assignment soundness refuted.** The recipient bound fails. The secret-only commitment remains conditional on the hash contract.

The entry omits a 160-bit check on the public recipient. It accepts a field outside the [D2 encoding](../../specification/SPECIFICATION.md#p-1).

The complete withdrawal specification fails on a public field outside the agent-selected recipient range. [Recipient refutation](../property_1/theorem_1.lean#L9) contradicts D2. The [remaining composition](theorem_3.lean#L16) still establishes the secret-only commitment under the hash contract.

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Canonical recipient encoding under D2 | not in the circuit | [`RLN.Withdraw.unsound`](theorem_3.lean#L10) | [Main](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) | none found |

The original, staged and generated entry all take a public field and leave it unused by the body. See the [D2 decision and provenance](../property_1/TRUSTBOUNDARY.md#case-analysis). The reference does not explicitly assign the address check to the circuit.

### Checked evidence

[Original entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) · [Generated main](../../transpile_lampe/withdraw-0.0.0/Extracted/Main.lean#L10)

[`RLN.Withdraw.unsound`](theorem_3.lean#L10) · The refutation holds for every candidate reference hash. Only the surviving guarantee uses the library premise.

## Circuit trust boundary

- **[`RLN.Contract1`](../../../../shared_proof_support/Contracts.lean#L16-L25)** · [unresolved]

  The library must implement [§3.2](../../specification/SPECIFICATION.md#32-poseidon) for one input. For each heap and vector, an [Omni postcondition excluding failure](../../../../shared_proof_support/Observation.lean#L5-L9) must hold for a return with the specified value and preserved caller cells. The [primitive definition](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/bn254.nr#L16-L45) and [round schedule](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/mod.nr#L49-L125) motivate this contract. The [successful calls](../../../../shared_proof_support/satisfiability/Hashes.lean) do not prove the mathematical correspondence. This is a Lean hypothesis, absent from the kernel axiom list. Without it, this proof does not identify the digest values.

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

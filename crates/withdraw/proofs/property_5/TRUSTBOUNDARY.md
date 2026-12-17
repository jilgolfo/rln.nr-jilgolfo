# Trust boundary for withdraw Q2.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

**v001** · For every public x and private w, the completeness requirement is the implication below.

**Identity commitment**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;C(t)=H_1(s)=C`$<br>Assumes `Unary` for Poseidon.

## Case analysis

**Verified under the stated Poseidon contract.** Choose the secret digest for the trace. The theorem supplies an execution at every canonical recipient, including the assigned one. [Entry steps](../../../../shared_proof_support/Hashes.lean#L38-L46) use the unary contract. The [local encoding](../property_4/theorem_4.lean#L8) survives without it. If the contract fails, the universal hash-dependent conclusion is unestablished.

### Checked evidence

[RLN.Withdraw.property_5](theorem_5.lean#L8) takes a valid assignment `hs` for [withdraw](../../src/main.nr#L3-L8). It also requires the primitive contract `h`.

The [specification](../../specification/SPECIFICATION.md#10-circuit-statement) fixes the quantifiers. See the [original entry](../../src/main.nr#L3-L8) and [translation](../../transpile_lampe/TRUSTBOUNDARY.md).

## Circuit trust boundary

- **Poseidon contract** · [unresolved]

  The premise [`h : Unary`](../../../../shared_proof_support/Hashes.lean#L10-L22) requires each extracted primitive in this entry environment to succeed and give exactly the [independent permutation](../../../../shared_proof_support/Ideal.lean) for all field inputs and admissible heaps. This covers one input. The [primitive source](../../../../external/poseidon/src/poseidon/bn254.nr#L15-L43), [protocol convention](../../specification/SPECIFICATION.md#32-poseidon) and [concrete execution](../satisfiability/theorem.lean#L12) support this interpretation. The universal implementation proof remains open. This premise imposes no encoding or entry acceptance condition.

- **Downstream use** · [unresolved]

  The verifier and registry must bind the full recipient to the proof and payout and validate the stake and withdrawal conditions. The user must sample a random secret. [Integration requirements](../../specification/SPECIFICATION.md#12-external-verification-requirements) apply outside the theorem. No caller implementation is present.

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Withdraw.property_5` has 152 distinct names. [102 environment and 46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [full call and BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

- `RLN.Withdraw.uniqueMain._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../shared_proof_support/Hashes.lean#L36) requires faithful compilation and execution.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts extensionality, classical choice and quotient reasoning for [field arithmetic](../../../../shared_proof_support/Ideal.lean) and, where used, [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84). See the [foundation declarations](../../transpile_lampe/TRUSTBOUNDARY.md).

</details>

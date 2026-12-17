# Trust boundary for withdraw P2.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

**v001** · For every public x and private w, the soundness requirement is the implication below.

**Identity commitment**<br>$`R(x,w)\Rightarrow`$<br>$`C=H_1(s)`$<br>Assumes `Unary` for Poseidon.

## Case analysis

**Verified under the stated Poseidon contract.** The only returned field is the unary digest. [Address substitution](../Binding.lean#L7-L10) in the accepted relation holds independently of the hash premise. [Entry steps](../../../../shared_proof_support/Hashes.lean#L38-L46) use the unary contract. The [local encoding](../property_4/theorem_4.lean#L8) survives without it. If the contract fails, the universal hash-dependent conclusion is unestablished.

### Checked evidence

[RLN.Withdraw.property_2](theorem_2.lean#L8) takes an accepted execution `hr` for [withdraw](../../src/main.nr#L3-L8). It also requires the primitive contract `h`.

The [specification](../../specification/SPECIFICATION.md#10-circuit-statement) fixes the quantifiers. See the [original entry](../../src/main.nr#L3-L8) and [translation](../../transpile_lampe/TRUSTBOUNDARY.md).

## Circuit trust boundary

- **Poseidon contract** · [unresolved]

  The premise [`h : Unary`](../../../../shared_proof_support/Hashes.lean#L10-L22) requires each extracted primitive in this entry environment to succeed and give exactly the [independent permutation](../../../../shared_proof_support/Ideal.lean) for all field inputs and admissible heaps. This covers one input. The [primitive source](../../../../external/poseidon/src/poseidon/bn254.nr#L15-L43), [protocol convention](../../specification/SPECIFICATION.md#32-poseidon) and [concrete execution](../satisfiability/theorem.lean#L12) support this interpretation. The universal implementation proof remains open. This premise imposes no encoding or entry acceptance condition.

- **Downstream use** · [unresolved]

  The verifier and registry must bind the full recipient to the proof and payout and validate the stake and withdrawal conditions. The user must sample a random secret. [Integration requirements](../../specification/SPECIFICATION.md#12-external-verification-requirements) apply outside the theorem. No caller implementation is present.

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Withdraw.property_2` has 152 distinct names. [102 environment and 46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [full call and BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

- `RLN.Withdraw.uniqueMain._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../shared_proof_support/Hashes.lean#L36) requires faithful compilation and execution.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts extensionality, classical choice and quotient reasoning for [field arithmetic](../../../../shared_proof_support/Ideal.lean) and, where used, [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84). See the [foundation declarations](../../transpile_lampe/TRUSTBOUNDARY.md).

</details>

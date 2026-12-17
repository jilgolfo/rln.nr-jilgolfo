# Trust boundary for withdraw P1.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

**v001** · For every public x and private w, the soundness requirement is the implication below.

**The recipient has no 160-bit check**<br>$`R(x,w)\Rightarrow`$<br>$`[A]\lt2^{160}`$.

## Case analysis

**F3 · Canonical recipient**

**The recipient has no 160-bit check.** The address can be $`2^{160}`$ even though D1 requires a canonical Ethereum encoding. The address never enters the commitment. This shows no proof substitution or payout theft. See [D1](../../specification/SPEC_DECISIONS.md#2-final-interpretations) and the [accepted assignment](../Examples.lean).

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Recipient encoding | not in the circuit | [RLN.Withdraw.property_1](theorem_1.lean#L8) | [Address](../../src/main.nr#L3-L8) · [patch](../../patches/src/main_patch.nr#L5-L10) · [translation](../../transpile_lampe/withdraw-0.0.0/Extracted/Main.lean#L10-L12) | none found |
| Successful return on the violating assignment | proved | [Execution](../Examples.lean) | [withdraw](../../src/main.nr#L3-L8) | not needed |

The original [withdraw](../../src/main.nr#L3-L8) takes fields without an earlier encoding check. The original beta.3 witness run and patched execution agree on the [listed inputs and returns](../Examples.lean). The [compatibility changes](../../transpile_lampe/TRUSTBOUNDARY.md) preserve these operands. The discrepancy was present before extraction. No verifier is included in the repository.

The [characterization](../../../../shared_proof_support/Hashes.lean#L45-L46) gives the commitment under Unary. [Address substitution](../Binding.lean#L7-L10) in R needs no such premise. The refutation itself is independent of this primitive contract. If the interface requires 20 bytes, reject larger values before conversion and bind the canonical recipient to the proof and payout.

### Checked evidence

[RLN.Withdraw.property_1](theorem_1.lean#L8) refutes the universal implication without additional hypotheses.

The [specification](../../specification/SPECIFICATION.md#10-circuit-statement) fixes the quantifiers. See the [original entry](../../src/main.nr#L3-L8) and [translation](../../transpile_lampe/TRUSTBOUNDARY.md).

## Circuit trust boundary

- **Poseidon contract** · [unresolved]

  The premise [`h : Unary`](../../../../shared_proof_support/Hashes.lean#L10-L22) requires each extracted primitive in this entry environment to succeed and give exactly the [independent permutation](../../../../shared_proof_support/Ideal.lean) for all field inputs and admissible heaps. This covers one input. The [primitive source](../../../../external/poseidon/src/poseidon/bn254.nr#L15-L43), [protocol convention](../../specification/SPECIFICATION.md#32-poseidon) and [concrete execution](../satisfiability/theorem.lean#L12) support this interpretation. The universal implementation proof remains open. This premise imposes no encoding or entry acceptance condition.

- **Downstream use** · [unresolved]

  The verifier and registry must bind the full recipient to the proof and payout and validate the stake and withdrawal conditions. The user must sample a random secret. [Integration requirements](../../specification/SPECIFICATION.md#12-external-verification-requirements) apply outside the theorem. No caller implementation is present.

The result concerns complete assignments. A deployment must check [protocol bindings](../../specification/SPECIFICATION.md#12-external-verification-requirements). This agent review does not establish a deployed exploit.

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Withdraw.property_1` has 152 distinct names. [102 environment and 46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [full environment and BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

- `RLN.Withdraw.wideCheck._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../crates/withdraw/proofs/Examples.lean#L6) requires faithful compilation and execution.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts extensionality, classical choice and quotient reasoning for [field arithmetic](../../../../shared_proof_support/Ideal.lean) and, where used, [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84). See the [foundation declarations](../../transpile_lampe/TRUSTBOUNDARY.md).

</details>

### Additional evidence for the retained guarantees

The [honest assignment](../Honest.lean#L4) satisfies the ideal predicate. Separate inventories follow for that check and the supporting implications.

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Withdraw.honest` has 50 distinct names. [46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

- `RLN.Withdraw.honest._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../crates/withdraw/proofs/Honest.lean#L4) requires faithful compilation and execution.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts extensionality, classical choice and quotient reasoning for [field arithmetic](../../../../shared_proof_support/Ideal.lean) and, where used, [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84). See the [foundation declarations](../../transpile_lampe/TRUSTBOUNDARY.md).

</details>

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Withdraw.substitute`, `RLN.Withdraw.characterization` has 152 distinct names. [102 environment and 46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [full environment and BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

- `RLN.Withdraw.uniqueMain._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../shared_proof_support/Hashes.lean#L36) requires faithful compilation and execution.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts extensionality, classical choice and quotient reasoning for [field arithmetic](../../../../shared_proof_support/Ideal.lean) and, where used, [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84). See the [foundation declarations](../../transpile_lampe/TRUSTBOUNDARY.md).

</details>

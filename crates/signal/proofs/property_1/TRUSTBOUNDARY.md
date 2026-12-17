# Trust boundary for signal P1.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

**v001** · For every public x and private w, the soundness requirement is the implication below.

**The comparison discards high bits**<br>$`R(x,w)\Rightarrow`$<br>$`0\le [m]\lt [L]\lt 2^{32}`$.

## Case analysis

**F1 · Counter range**

**The comparison discards high bits.** At limit one, IDs zero and $`2^{32}`$ yield the same comparison and root but different nullifiers. A prover can use an extra counter slot at the circuit boundary. A limit of $`2^{32}+1`$ also passes for ID zero. The full ID enters the slope and the full limit enters the leaf. See [Range](../../specification/SPECIFICATION.md#p-1) and the [accepted assignment](../Examples.lean).

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Original width and order | not in the circuit | [RLN.Signal.property_1](theorem_1.lean#L8) | [Casts](../../src/utils.nr#L19-L24) · [patch](../../patches/src/utils_patch.nr#L23-L28) · [translation](../../transpile_lampe/signal-0.0.0/Extracted/Utils.lean#L23-L28) | none found |
| Original ID below limit | not in the circuit | [Full ID](../Examples.lean#L15-L18) | [Use in slope](../../src/main.nr#L31-L36) | none found |
| Original limit fits 32 bits | not in the circuit | [Wide limit](../property_1/theorem_1.lean#L11) | [Leaf](../../src/main.nr#L24-L32) | none found |
| Successful return on the violating assignment | proved | [Execution](../Examples.lean) | [signal](../../src/main.nr#L15-L41) | not needed |

The original [signal](../../src/main.nr#L15-L41) takes fields without an earlier encoding check. The original beta.3 witness run and patched execution agree on the [listed inputs and returns](../Examples.lean). The [compatibility changes](../../transpile_lampe/TRUSTBOUNDARY.md) preserve these operands. The discrepancy was present before extraction. No verifier is included in the repository.

The [retained implication](../Retained.lean#L12-L20) gives a counter residue below the limit, an equivalent binary path, the root on binary inputs, the share and the nullifier under Hashes. The refutation itself is independent of this primitive contract.

[The caller](../../src/main.nr#L15-L42) passes the original fields through [the patched entry](../../patches/src/main_patch.nr#L17-L44) to the [translated operations](../../transpile_lampe/signal-0.0.0/Extracted/Main.lean#L12-L21). Constrain both original representatives to the selected width before comparing them. Check boundary values and the high-bit examples against the resulting constraints.

### Checked evidence

[RLN.Signal.property_1](theorem_1.lean#L8) refutes the universal implication without additional hypotheses. The separate [limit result](theorem_1.lean#L11) checks the other operand.

The [specification](../../specification/SPECIFICATION.md#10-circuit-statement) fixes the quantifiers. See the [original entry](../../src/main.nr#L15-L42) and [translation](../../transpile_lampe/TRUSTBOUNDARY.md).

## Circuit trust boundary

- **Poseidon contract** · [unresolved]

  The premise [`h : Hashes`](../../../../shared_proof_support/Hashes.lean#L10-L22) requires each extracted primitive in this entry environment to succeed and give exactly the [independent permutation](../../../../shared_proof_support/Ideal.lean) for all field inputs and admissible heaps. This covers one, two and three inputs, with preservation of the live accumulator for a pair. The [primitive source](../../../../external/poseidon/src/poseidon/bn254.nr#L15-L43), [protocol convention](../../specification/SPECIFICATION.md#32-poseidon) and [concrete execution](../satisfiability/theorem.lean#L13) support this interpretation. The universal implementation proof remains open. This premise imposes no encoding or entry acceptance condition.

- **Downstream use** · [unresolved]

  The verifier must bind signal and epoch context, clients must recognize the root and the application must track nullifiers and distinct interpolation coordinates. The user must sample a random secret. [Integration requirements](../../specification/SPECIFICATION.md#12-external-verification-requirements) apply outside the theorem. No caller implementation is present.

The result concerns complete assignments. A deployment must check [protocol bindings](../../specification/SPECIFICATION.md#12-external-verification-requirements). This agent review does not establish a deployed exploit.

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Signal.property_1`, `RLN.Signal.limitTooWide` has 153 distinct names. [102 environment and 46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [full environment and BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

- `RLN.Signal.highCheck._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../crates/signal/proofs/Examples.lean#L21) requires faithful compilation and execution.

- `RLN.Signal.largeCheck._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../crates/signal/proofs/Examples.lean#L18) requires faithful compilation and execution.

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

The kernel inventory for `RLN.Signal.honest` has 50 distinct names. [46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

- `RLN.Signal.honest._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../crates/signal/proofs/Honest.lean#L4) requires faithful compilation and execution.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts extensionality, classical choice and quotient reasoning for [field arithmetic](../../../../shared_proof_support/Ideal.lean) and, where used, [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84). See the [foundation declarations](../../transpile_lampe/TRUSTBOUNDARY.md).

</details>

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Signal.residue`, `RLN.Signal.retained`, `RLN.Signal.characterization` has 154 distinct names. [102 environment and 46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [full environment and BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

- `RLN.Signal.uniqueFold._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../crates/signal/proofs/Fold.lean#L22) requires faithful compilation and execution.

- `RLN.Signal.uniqueLT._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../shared_proof_support/Hashes.lean#L65) requires faithful compilation and execution.

- `RLN.Signal.uniqueMain._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../crates/signal/proofs/Characterization.lean#L8) requires faithful compilation and execution.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts extensionality, classical choice and quotient reasoning for [field arithmetic](../../../../shared_proof_support/Ideal.lean) and, where used, [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84). See the [foundation declarations](../../transpile_lampe/TRUSTBOUNDARY.md).

</details>

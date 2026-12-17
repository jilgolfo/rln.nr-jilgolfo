# Trust boundary for signal P2.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

**v001** · For every public x and private w, the soundness requirement is the implication below.

**Path directions need no bit encoding**<br>$`R(x,w)\Rightarrow`$<br>$`\forall i\lt16,\ d_i\in\{0,1\}`$.

## Case analysis

**F2 · Binary path**

**Path directions need no bit encoding.** The first direction can be two. Equality to one yields false, just as for zero. The same public output also has a binary path, so this witness discrepancy does not demonstrate false public membership. See [Binary path](../../specification/SPECIFICATION.md#p-2) and the [accepted assignment](../Examples.lean).

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Direction encoding | not in the circuit | [RLN.Signal.property_2](theorem_2.lean#L8) | [Fold](../../src/utils.nr#L5-L17) · [patch](../../patches/src/utils_patch.nr#L7-L21) · [translation](../../transpile_lampe/signal-0.0.0/Extracted/Utils.lean#L10-L21) | none found |
| Binary input direction | not in the circuit | [Nonbit](../property_2/theorem_2.lean#L8) | [Test](../../src/utils.nr#L9-L13) | none found |
| Successful return on the violating assignment | proved | [Execution](../Examples.lean) | [signal](../../src/main.nr#L15-L41) | not needed |

The original [signal](../../src/main.nr#L15-L41) takes fields without an earlier encoding check. The original beta.3 witness run and patched execution agree on the [listed inputs and returns](../Examples.lean). The [compatibility changes](../../transpile_lampe/TRUSTBOUNDARY.md) preserve these operands. The discrepancy was present before extraction. No verifier is included in the repository.

The [retained implication](../Retained.lean#L12-L20) gives a counter residue below the limit, an equivalent binary path, the root on binary inputs, the share and the nullifier under Hashes. The refutation itself is independent of this primitive contract.

[The caller](../../src/main.nr#L15-L42) passes the original fields through [the patched entry](../../patches/src/main_patch.nr#L17-L44) to the [translated operations](../../transpile_lampe/signal-0.0.0/Extracted/Main.lean#L12-L21). Enforce that each supplied direction equals zero or one if canonical witnesses are required.

### Checked evidence

[RLN.Signal.property_2](theorem_2.lean#L8) refutes the universal implication without additional hypotheses.

The [specification](../../specification/SPECIFICATION.md#10-circuit-statement) fixes the quantifiers. See the [original entry](../../src/main.nr#L15-L42) and [translation](../../transpile_lampe/TRUSTBOUNDARY.md).

## Circuit trust boundary

- **Poseidon contract** · [unresolved]

  The premise [`h : Hashes`](../../../../shared_proof_support/Hashes.lean#L10-L22) requires each extracted primitive in this entry environment to succeed and give exactly the [independent permutation](../../../../shared_proof_support/Ideal.lean) for all field inputs and admissible heaps. This covers one, two and three inputs, with preservation of the live accumulator for a pair. The [primitive source](../../../../external/poseidon/src/poseidon/bn254.nr#L15-L43), [protocol convention](../../specification/SPECIFICATION.md#32-poseidon) and [concrete execution](../satisfiability/theorem.lean#L13) support this interpretation. The universal implementation proof remains open. This premise imposes no encoding or entry acceptance condition.

- **Downstream use** · [unresolved]

  The verifier must bind signal and epoch context, clients must recognize the root and the application must track nullifiers and distinct interpolation coordinates. The user must sample a random secret. [Integration requirements](../../specification/SPECIFICATION.md#12-external-verification-requirements) apply outside the theorem. No caller implementation is present.

The result concerns complete assignments. A deployment must check [protocol bindings](../../specification/SPECIFICATION.md#12-external-verification-requirements). This agent review does not establish a deployed exploit.

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Signal.property_2` has 152 distinct names. [102 environment and 46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [full call and BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

- `RLN.Signal.nonbitCheck._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../crates/signal/proofs/Examples.lean#L24) requires faithful compilation and execution.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts extensionality, classical choice and quotient reasoning for [field arithmetic](../../../../shared_proof_support/Ideal.lean) and, where used, [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84). See the [foundation declarations](../../transpile_lampe/TRUSTBOUNDARY.md).

</details>

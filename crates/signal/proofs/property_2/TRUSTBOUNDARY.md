# Trust boundary for signal P2.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

For every public x and private w, **Path directions need no bit encoding**<br>$`R(x,w)\Rightarrow`$<br>$`\forall i\lt16,\ d_i\in\{0,1\}`$.

## Checked declaration

[RLN.Signal.property_2](theorem_2.lean#L8) refutes the universal implication without additional hypotheses.

## Case analysis

**Path directions need no bit encoding.** The first direction can be two. Equality to one yields false, just as for zero. The same public output also has a binary path, so this witness discrepancy does not demonstrate false public membership. See [Binary path](../../specification/SPECIFICATION.md#p-2) and the [accepted assignment](../Examples.lean).

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Path directions need no bit encoding | not in the circuit | [RLN.Signal.property_2](theorem_2.lean#L8) | [Fold](../../src/utils.nr#L5-L17) · [patch](../../patches/src/utils_patch.nr#L7-L21) · [translation](../../transpile_lampe/signal-0.0.0/Extracted/Utils.lean#L10-L21) | none found |
| Successful return on the violating assignment | proved | [Execution](../Examples.lean) | [signal](../../src/main.nr#L15-L41) | not needed |

The original [signal](../../src/main.nr#L15-L41) takes fields without an earlier encoding check. The original beta.3 witness run and patched execution agree on the [listed inputs and returns](../Examples.lean). The [compatibility changes](../../transpile_lampe/TRUSTBOUNDARY.md) preserve these operands. The discrepancy was present before extraction. No verifier is included in the repository.

## Circuit trust boundary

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

  The agent review accepts these foundations for logical extensionality, classical witnesses and finite-map quotients in the [entry](../../transpile_lampe/TRUSTBOUNDARY.md) and [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84).

</details>

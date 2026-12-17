# Trust boundary for signal P1.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

For every public x and private w, **The comparison discards high bits**<br>$`R(x,w)\Rightarrow`$<br>$`0\le [m]\lt [L]\lt 2^{32}`$.

## Checked declaration

[RLN.Signal.property_1](theorem_1.lean#L8) refutes the universal implication without additional hypotheses. The separate [limit result](theorem_1.lean#L11) checks the other operand.

## Case analysis

**The comparison discards high bits.** At limit one, IDs zero and $`2^{32}`$ yield the same comparison and root but different nullifiers. A prover can use an extra counter slot at the circuit boundary. A limit of $`2^{32}+1`$ also passes for ID zero. The full ID enters the slope and the full limit enters the leaf. See [Range](../../specification/SPECIFICATION.md#p-1) and the [accepted assignment](../Examples.lean).

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| The comparison discards high bits | not in the circuit | [RLN.Signal.property_1](theorem_1.lean#L8) | [Casts](../../src/utils.nr#L19-L24) · [patch](../../patches/src/utils_patch.nr#L23-L28) · [translation](../../transpile_lampe/signal-0.0.0/Extracted/Utils.lean#L23-L28) | none found |
| Successful return on the violating assignment | proved | [Execution](../Examples.lean) | [signal](../../src/main.nr#L15-L41) | not needed |

The original [signal](../../src/main.nr#L15-L41) takes fields without an earlier encoding check. The original beta.3 witness run and patched execution agree on the [listed inputs and returns](../Examples.lean). The [compatibility changes](../../transpile_lampe/TRUSTBOUNDARY.md) preserve these operands. The discrepancy was present before extraction. No verifier is included in the repository.

## Circuit trust boundary

The result concerns complete assignments. A deployment must check [protocol bindings](../../specification/SPECIFICATION.md#12-external-verification-requirements). This agent review does not establish a deployed exploit.

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Signal.property_1`, `RLN.Signal.limitTooWide` has 153 distinct names. [102 environment and 46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [full call and BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

- `RLN.Signal.highCheck._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../crates/signal/proofs/Examples.lean#L21) requires faithful compilation and execution.

- `RLN.Signal.largeCheck._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../crates/signal/proofs/Examples.lean#L18) requires faithful compilation and execution.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts these foundations for logical extensionality, classical witnesses and finite-map quotients in the [entry](../../transpile_lampe/TRUSTBOUNDARY.md) and [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84).

</details>

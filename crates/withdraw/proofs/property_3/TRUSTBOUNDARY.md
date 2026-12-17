# Trust boundary for withdraw P-shared.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

For every public x and private w, **The recipient has no 160-bit check**<br>$`R(x,w)\Rightarrow`$<br>$`S(x,w)`$.

## Checked declaration

[RLN.Withdraw.property_3](theorem_3.lean#L8) refutes the universal implication without additional hypotheses.

## Case analysis

**The recipient has no 160-bit check.** The address can be $`2^{160}`$ even though D1 requires a canonical Ethereum encoding. The address never enters the commitment. This shows no proof substitution or payout theft. The same violation refutes the full conjunction. See [D1](../../specification/SPEC_DECISIONS.md#2-gap-decisions) and the [accepted assignment](../Examples.lean).

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| The recipient has no 160-bit check | not in the circuit | [RLN.Withdraw.property_3](theorem_3.lean#L8) | [Address](../../src/main.nr#L3-L8) · [patch](../../patches/src/main_patch.nr#L5-L10) · [translation](../../transpile_lampe/withdraw-0.0.0/Extracted/Main.lean#L10-L12) | none found |
| Successful return on the violating assignment | proved | [Execution](../Examples.lean) | [withdraw](../../src/main.nr#L3-L8) | not needed |

The original [withdraw](../../src/main.nr#L3-L8) takes fields without an earlier encoding check. The original beta.3 witness run and patched execution agree on the [listed inputs and returns](../Examples.lean). The [compatibility changes](../../transpile_lampe/TRUSTBOUNDARY.md) preserve these operands. The discrepancy was present before extraction. No verifier is included in the repository.

## Circuit trust boundary

The result concerns complete assignments. A deployment must check [protocol bindings](../../specification/SPECIFICATION.md#12-external-verification-requirements). This agent review does not establish a deployed exploit.

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Withdraw.property_3` has 152 distinct names. [102 environment and 46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [full call and BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

- `RLN.Withdraw.wideCheck._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../crates/withdraw/proofs/Examples.lean#L6) requires faithful compilation and execution.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts these foundations for logical extensionality, classical witnesses and finite-map quotients in the [entry](../../transpile_lampe/TRUSTBOUNDARY.md) and [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84).

</details>

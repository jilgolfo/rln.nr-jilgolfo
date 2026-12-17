# Trust boundary for withdraw Q1.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

For every public x and private w, **Recipient encoding**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;A(t)=A\land [A]\lt2^{160}`$

## Checked declaration

[RLN.Withdraw.property_4](theorem_4.lean#L8) takes a valid assignment `hs` for [withdraw](../../src/main.nr#L3-L8). No hash hypothesis enters this local result.

## Case analysis

The original scalar is the local trace witness, including zero and the largest 160-bit address. The valid assignment supplies the bound. [Joint acceptance](../property_6/theorem_6.lean#L8) separately uses Poseidon.

## Circuit trust boundary

- **Downstream use** · [unresolved]

  The verifier and registry must bind the full recipient to the proof and payout and validate the stake and withdrawal conditions. The user must sample a random secret. [Integration requirements](../../specification/SPECIFICATION.md#12-external-verification-requirements) apply outside the theorem. No caller implementation is present.

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Withdraw.property_4` has 49 distinct names. [46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [full call and BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts these foundations for logical extensionality, classical witnesses and finite-map quotients in the [entry](../../transpile_lampe/TRUSTBOUNDARY.md) and [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84).

</details>

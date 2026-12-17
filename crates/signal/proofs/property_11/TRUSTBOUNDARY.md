# Trust boundary for signal Q5.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

For every public x and private w, **Nullifier**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;n=H_1(a(t))`$.

## Checked declaration

No checked theorem is available.

## Case analysis

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Nullifier | proof open | none | [main](../../src/main.nr#L15-L42) | none found |

Nullifier still needs a completeness proof.

## Circuit trust boundary

[Extraction assumptions](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

<details>
<summary>Compiler assumptions</summary>

Kernel dependencies await a checked theorem.

</details>

<details>
<summary>Lean standard assumptions</summary>

Kernel dependencies await a checked theorem.

</details>

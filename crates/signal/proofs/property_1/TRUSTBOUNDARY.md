# Trust boundary for signal P1.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

For every public x and private w, **Counter range**<br>$`R(x,w)\Rightarrow`$<br>$`0\le [m]\lt [L]\lt 2^{32}`$.

## Checked declaration

No checked theorem is available.

## Case analysis

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Counter range | proof open | none | [main](../../src/main.nr#L15-L42) | none found |

Counter range still needs a soundness proof.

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

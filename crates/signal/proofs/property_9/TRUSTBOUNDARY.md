# Trust boundary for signal Q3.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

For every public x and private w, **Rate commitment and root**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;z_0(t)=H_2(H_1(s),L)\land (\forall i\lt16,\ z_{i+1}(t)=M(z_i(t),b_i,j_i(t)))\land z_{16}(t)=r`$.

## Checked declaration

No checked theorem is available.

## Case analysis

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Rate commitment and root | proof open | none | [main](../../src/main.nr#L15-L42) | none found |

Rate commitment and root still needs a completeness proof.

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

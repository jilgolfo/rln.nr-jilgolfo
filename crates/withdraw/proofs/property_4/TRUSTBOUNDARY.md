# Trust boundary for withdraw Q1.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

Supply the canonical address for every ABI assignment. $`S(x,w)\Rightarrow \exists t,\ A_t=A,\ [A_t]\lt2^{160}`$

## Checked declaration

No checked property theorem is available yet.

## Case analysis

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Supply the canonical address | proof open | none | [Main](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) | none found |

Check supply the canonical address on the generated call.

## Circuit trust boundary

No external proof was supplied.

<details>
<summary>Compiler assumptions</summary>

Kernel dependencies await a checked theorem.

</details>

<details>
<summary>Lean standard assumptions</summary>

Kernel dependencies await a checked theorem.

</details>

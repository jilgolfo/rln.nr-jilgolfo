# Trust boundary for signal Q1.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

**v001** · For every public x and private w, the completeness requirement is the implication below.

**Counter range**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;[m]_{32}=[m]\land [L]_{32}=[L]\land [m]_{32}\lt [L]_{32}`$

## Case analysis

**Verified local construction.** Both words equal the supplied representatives by strict order and the limit bound. [The actual helper](../../../../shared_proof_support/Hashes.lean#L62-L76) therefore succeeds, including at the largest valid ID for each limit. [Joint acceptance](../property_12/theorem_12.lean#L8) separately uses Poseidon.

### Checked evidence

[RLN.Signal.property_7](theorem_7.lean#L8) takes a valid assignment `hs` for [signal](../../src/main.nr#L15-L42). No hash hypothesis enters this local result.

The [specification](../../specification/SPECIFICATION.md#10-circuit-statement) fixes the quantifiers. See the [original entry](../../src/main.nr#L15-L42) and [translation](../../transpile_lampe/TRUSTBOUNDARY.md). The [comparison](../../src/utils.nr#L19-L24) uses two unsigned words.

## Circuit trust boundary

- **Downstream use** · [unresolved]

  The verifier must bind signal and epoch context, clients must recognize the root and the application must track nullifiers and distinct interpolation coordinates. The user must sample a random secret. [Integration requirements](../../specification/SPECIFICATION.md#12-external-verification-requirements) apply outside the theorem. No caller implementation is present.

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Signal.property_7` has 152 distinct names. [102 environment and 46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [full call and BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

- `RLN.Signal.uniqueLT._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../shared_proof_support/Hashes.lean#L65) requires faithful compilation and execution.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts extensionality, classical choice and quotient reasoning for [field arithmetic](../../../../shared_proof_support/Ideal.lean) and, where used, [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84). See the [foundation declarations](../../transpile_lampe/TRUSTBOUNDARY.md).

</details>

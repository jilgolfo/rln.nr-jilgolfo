# Trust boundary for signal Q2.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

**v001** · For every public x and private w, the completeness requirement is the implication below.

**Binary path**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;\forall i\lt16,\ j_i(t)=[d_i]\land j_i(t)\in\{0,1\}`$

## Case analysis

**Verified local construction.** [All sixteen selectors](../Characterization.lean#L62-L69) equal the supplied bits. These selectors form the local trace. The [fold](../Fold.lean#L52) consumes them in the composed execution. [Joint acceptance](../property_12/theorem_12.lean#L8) separately uses Poseidon.

### Checked evidence

[RLN.Signal.property_8](theorem_8.lean#L8) takes a valid assignment `hs` for [signal](../../src/main.nr#L15-L42). No hash hypothesis enters this local result.

The [specification](../../specification/SPECIFICATION.md#10-circuit-statement) fixes the quantifiers. See the [original entry](../../src/main.nr#L15-L42) and [translation](../../transpile_lampe/TRUSTBOUNDARY.md). The [path helper](../../src/utils.nr#L5-L17) uses equality to one for its selector.

## Circuit trust boundary

- **Downstream use** · [unresolved]

  The verifier must bind signal and epoch context, clients must recognize the root and the application must track nullifiers and distinct interpolation coordinates. The user must sample a random secret. [Integration requirements](../../specification/SPECIFICATION.md#12-external-verification-requirements) apply outside the theorem. No caller implementation is present.

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Signal.property_8` has 49 distinct names. [46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts extensionality, classical choice and quotient reasoning for [field arithmetic](../../../../shared_proof_support/Ideal.lean) and, where used, [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84). See the [foundation declarations](../../transpile_lampe/TRUSTBOUNDARY.md).

</details>

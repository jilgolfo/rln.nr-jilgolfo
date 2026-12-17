# Trust boundary for signal Q3.1

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

**v001** · For every public x and private w, the completeness requirement is the implication below.

**Rate commitment and root**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;z_0(t)=H_2(H_1(s),L)\land (\forall i\lt16,\ z_{i+1}(t)=M(z_i(t),b_i,j_i(t)))\land z_{16}(t)=r`$<br>Assumes `Hashes` for Poseidon.

## Case analysis

**Verified under the stated Poseidon contract.** The trace is the sequence of prefixes of the [ordered fold](../Fold.lean#L7-L18) starting at the rate commitment. [Loop induction](../Loop.lean#L88) maintains the accumulator for every index. The helper and entry both return the assigned root. [Entry steps](../Characterization.lean#L12-L45) use the [stateful fold](../Fold.lean#L52) and [comparison](../../../../shared_proof_support/Hashes.lean#L67-L76). The local [word](../property_7/theorem_7.lean#L8) and [selector](../property_8/theorem_8.lean#L8) constructions survive without the premise. If the contract fails, the universal hash-dependent conclusion is unestablished.

### Checked evidence

[RLN.Signal.property_9](theorem_9.lean#L8) takes a valid assignment `hs` for [signal](../../src/main.nr#L15-L42). It also requires the primitive contract `h`.

The [specification](../../specification/SPECIFICATION.md#10-circuit-statement) fixes the quantifiers. See the [original entry](../../src/main.nr#L15-L42) and [translation](../../transpile_lampe/TRUSTBOUNDARY.md). The [path helper](../../src/utils.nr#L5-L17) uses equality to one for its selector.

## Circuit trust boundary

- **Poseidon contract** · [unresolved]

  The premise [`h : Hashes`](../../../../shared_proof_support/Hashes.lean#L10-L22) requires each extracted primitive in this entry environment to succeed and give exactly the [independent permutation](../../../../shared_proof_support/Ideal.lean) for all field inputs and admissible heaps. This covers one, two and three inputs, with preservation of the live accumulator for a pair. The [primitive source](../../../../external/poseidon/src/poseidon/bn254.nr#L15-L43), [protocol convention](../../specification/SPECIFICATION.md#32-poseidon) and [concrete execution](../satisfiability/theorem.lean#L13) support this interpretation. The universal implementation proof remains open. This premise imposes no encoding or entry acceptance condition.

- **Downstream use** · [unresolved]

  The verifier must bind signal and epoch context, clients must recognize the root and the application must track nullifiers and distinct interpolation coordinates. The user must sample a random secret. [Integration requirements](../../specification/SPECIFICATION.md#12-external-verification-requirements) apply outside the theorem. No caller implementation is present.

<details>
<summary>Compiler assumptions</summary>

The kernel inventory for `RLN.Signal.property_9` has 154 distinct names. [102 environment and 46 field certificate decisions](../../../../ENVIRONMENT.md) enter through the [full call and BN254 parameter](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). Their execution and [Noir correspondence](../../transpile_lampe/TRUSTBOUNDARY.md) remain unresolved.

- `RLN.Signal.uniqueFold._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../crates/signal/proofs/Fold.lean#L22) requires faithful compilation and execution.

- `RLN.Signal.uniqueLT._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../shared_proof_support/Hashes.lean#L65) requires faithful compilation and execution.

- `RLN.Signal.uniqueMain._native.native_decide.ax_1_1` · [unresolved]

  [Native computation](../../../../crates/signal/proofs/Characterization.lean#L8) requires faithful compilation and execution.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  The agent review accepts extensionality, classical choice and quotient reasoning for [field arithmetic](../../../../shared_proof_support/Ideal.lean) and, where used, [heap semantics](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84). See the [foundation declarations](../../transpile_lampe/TRUSTBOUNDARY.md).

</details>

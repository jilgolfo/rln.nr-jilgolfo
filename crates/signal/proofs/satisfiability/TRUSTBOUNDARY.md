# Trust boundary for signal satisfiability

[Proposition index](../../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

**v001** · There exist public x and private w satisfying R(x,w) in the extracted BN254 model. No values were fixed. Secret and limit are one. ID, siblings and directions are zero. The public coordinate and external nullifier are three and four. The return is the ordered triple of share, root and nullifier.

## Case analysis

**Verified existence.** The proof fixes a concrete witness and the entire public return.

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| The actual call succeeds | proved | [Candidate](Candidate.lean#L14) and [invocation](../../../../shared_proof_support/satisfiability/Ops.lean#L36-L53) | [main](../../src/main.nr#L15-L42) | not needed |
| All public outputs match | proved | [Return relation](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54) | [ABI](../../src/main.nr#L15-L42) | not needed |

[Assembly](../../../../shared_proof_support/satisfiability/Compile.lean#L139-L155) produces proof terms that require function membership, specialization and definitional equality with the actual body. [Heap and loop rules](../../../../shared_proof_support/satisfiability/Core.lean#L85-L215) account for every fresh address and retain other live locations. The final state is existential inside the success postcondition. Failure cannot satisfy it. The [bit witness](../../../../shared_proof_support/satisfiability/Ops.lean#L67-L76) must recompose to the field operand. A successful sample does not establish correctness for all inputs.

### Checked evidence

[`RLN.Signal.satisfiable`](theorem.lean#L13) has no hypotheses. [Assignments and computation](Candidate.lean) reproduce Nargo 1.0.0-beta.3 output from the unmodified package, reduced to canonical field representatives. The Lean proof checks these values independently of Nargo.

## Circuit trust boundary

- **Transfer to Noir** · [unresolved]

  The [extraction argument](../../transpile_lampe/TRUSTBOUNDARY.md) covers the hash migration and internal witness projections. Correspondence with the compiled proving system remains outside the theorem. Protocol registration and authorization play no role in this existence result.

<details>
<summary>Compiler assumptions</summary>

- `RLN.Signal.computation._native.native_decide.ax_1_1` · [unresolved]

  [Native decision](Candidate.lean#L14) compares evaluator output with the public assignment. It relies on Lean compilation and execution. [102 environment and 46 field certificate decisions](../../../../ENVIRONMENT.md) are the remaining compiler-generated entries. The entry uses [the full environment and field](../../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). The kernel query for this theorem gave 152 names including the foundations below.

</details>

<details>
<summary>Lean standard assumptions</summary>

- `propext`, `Classical.choice`, `Quot.sound` · [resolved]

  Accepted by this agent review as Lean foundations. [The entry](../../transpile_lampe/TRUSTBOUNDARY.md) and [heap obligations](../../../../shared_proof_support/satisfiability/Core.lean#L9-L84) depend on extensionality, classical witnesses and quotient-based finite maps.

</details>

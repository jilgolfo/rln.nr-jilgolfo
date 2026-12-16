# Trust boundary for withdraw extraction

[Proposition index](../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

Build v001. For R(x,w), x contains the public address and returned identity commitment, and w contains the secret. The extracted entry should preserve both inputs and return the unary Poseidon hash of the secret for every address.

## Case analysis

The byte comparison and compilation passed. The source-to-model transfer remains a compiler assumption.

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Commitment calculation | proved | [Under hash contracts](../proofs/property_2/theorem_2.lean) | [Hash and return](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) | not needed |
| Recipient authorization | not in the circuit | none | [Public address parameter](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) | none found |

The [entry proof](../proofs/satisfiability/theorem.lean) establishes successful execution of the patched call. Separate [property reports](../TRUSTBOUNDARY_INDEX.md) identify conditional results, accepted violations and the limits of transfer to the original source.

### Checked evidence

[Original main](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) · [Generated declaration](withdraw-0.0.0/Extracted/Main.lean#L10)

The inspected [`withdraw-0.0.0::main`](withdraw-0.0.0/Extracted/Main.lean#L10-L16) constructs a singleton secret array and calls [`hash_1`](../../../external/poseidon/transpile_lampe/TRUSTBOUNDARY.md). Its [environment](withdraw-0.0.0/Extracted.lean) includes the external and standard library definitions.

The agent review reproduced the generated files byte for byte. Lean 4.29.1 compiled the definitions. The agent review checked the named declarations and their environment with `Lean.collectAxioms`. This inventory credits no validation theorem.

## Circuit trust boundary

- **Recipient binding** · [unresolved]

  The address appears in the public interface. The returned hash uses only the secret. Any claim about front-running also requires evidence that the proof system binds public inputs and the withdrawal contract uses the bound address for payment. Neither component is in the selected workspace. [Withdrawal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#withdrawal)

<details>
<summary>Compiler assumptions</summary>

- **Generated environment** · [unresolved]

  The standard library contributes 102 compiler-generated decisions for the two ECDSA curves through the environment. The individual circuit and hash definitions use only standard Lean assumptions. [Full names, consuming lemmas and source lines](../../../shared_proof_support/ENVIRONMENT.md)

- **Source correspondence** · [unresolved]

  The [manifest](../patches/Nargo.toml.diff) and [import](../patches/src/main.diff) select the shared legacy hash implementation. The generated function signature carries both inputs. Public visibility comes from the original ABI.

- **Extractor and runtime** · [unresolved]

  The agent review relies on Lampe to preserve bindings and control flow. The [local Nargo patch](../../../shared_proof_support/helper/global/nargo-cache.diff) redirects the cache lock for manifest resolution. The staged manifests contain only local dependencies. [Nargo cache location](https://github.com/noir-lang/noir/blob/74d6be658e1ad252f87943292ba09bdd4da80bd4/tooling/nargo_toml/src/git.rs#L15-L33) · [Lampe extraction](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/src/project.rs#L98-L145)

</details>

<details>
<summary>Lean standard assumptions</summary>

The standard assumptions for the inspected declarations and environment follow. The following paths start at [the array construction in main](withdraw-0.0.0/Extracted/Main.lean#L11).

- `propext` · [resolved] The `mkArray` rule uses `Lampe.Builtin.newGenericPureBuiltin._proof_1`, whose simplification uses `eq_true`. [Array.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Array.lean#L83-L86) · [Basic.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Basic.lean#L144-L156)
- `Quot.sound` · [resolved] `Expr.callBuiltin` carries a frame rule using `Finmap.Disjoint`. Membership uses multiset keys and `Multiset.map._proof_1`. [Builtin frame](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Basic.lean#L55-L71)
- `Classical.choice` · [resolved] `mkArray` calls `HList.toVec` and `HList.toList`. Their length argument uses `List.replicate_cons` and classical decidability through the order lemmas in its proof. [Array.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Array.lean#L83-L86) · [Basic.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Basic.lean#L7-L44)

</details>

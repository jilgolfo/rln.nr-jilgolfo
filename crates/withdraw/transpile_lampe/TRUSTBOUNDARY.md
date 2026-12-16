# Trust boundary for withdraw extraction

## Claim

For R(x,w), x contains the public address and returned identity commitment, and w contains the secret. The extracted entry should preserve both inputs and return the unary Poseidon hash of the secret for every address.

## Checked declaration

The inspected [`withdraw-0.0.0::main`](withdraw-0.0.0/Extracted/Main.lean#L10-L16) constructs a singleton secret array and calls [`hash_1`](../../../external/poseidon/transpile_lampe/TRUSTBOUNDARY.md). Its [environment](withdraw-0.0.0/Extracted.lean) includes the external and standard library definitions.

The agent review reproduced the generated files byte for byte. Compilation and kernel inspection are pending. This inventory credits no validation theorem.

## Case analysis

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Commitment calculation | proof open | none | [Hash and return](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) | not needed |
| Recipient authorization | not in the circuit | none | [Public address parameter](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) | none found |

The next step is to compile the generated definitions against the pinned dependencies and inspect their kernel dependencies. Extraction alone leaves successful execution open.

## Circuit trust boundary

- **Recipient binding** · [unresolved]

  The address appears in the public interface. The returned hash uses only the secret. Any claim about front-running also requires evidence that the proof system binds public inputs and the withdrawal contract uses the bound address for payment. Neither component is in the selected workspace. [Withdrawal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#withdrawal)

<details>
<summary>Compiler assumptions</summary>

- **Source correspondence** · [unresolved]

  The [manifest](../patches/Nargo.toml.diff) and [import](../patches/src/main.diff) select the shared legacy hash implementation. The generated function signature carries both inputs. Public visibility comes from the original ABI.

- **Extractor and runtime** · [unresolved]

  The agent review relies on Lampe to preserve bindings and control flow. The [local Nargo patch](../../../shared_proof_support/helper/global/nargo-cache.diff) redirects the cache lock for manifest resolution. The staged manifests contain only local dependencies. [Nargo cache location](https://github.com/noir-lang/noir/blob/74d6be658e1ad252f87943292ba09bdd4da80bd4/tooling/nargo_toml/src/git.rs#L15-L33) · [Lampe extraction](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/src/project.rs#L98-L145)

</details>

<details>
<summary>Lean standard assumptions</summary>

The kernel dependency inventory awaits compilation and a `Lean.collectAxioms` check on the named declarations.

</details>

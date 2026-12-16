// * reason: The pinned standard library moved Poseidon to a separate package.
// equivalence argument: The referenced BN254 hash code and parameters agree with Noir 1fa0dd95.
use poseidon::poseidon::bn254::hash_1;

fn main(
    identity_secret: Field,
    _address: pub Field,
) -> pub Field {
    hash_1([identity_secret])
}
// * reason: The Lampe Noir frontend lacks the former standard module.
// equivalence argument: The isolated BN254 hash has the same state, rounds and constants as beta.3.
use poseidon::poseidon::bn254::hash_1;

fn main(
    identity_secret: Field,
    _address: pub Field,
) -> pub Field {
    hash_1([identity_secret])
}
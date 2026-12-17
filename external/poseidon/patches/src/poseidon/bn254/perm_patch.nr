// Instantiations of Poseidon permutation for the prime field of the same order as BN254
use crate::poseidon::bn254::consts;
use crate::poseidon::permute;

#[field(bn254)]
pub fn x5_2(mut state: [Field; 2]) -> [Field; 2] {
    state = permute(consts::x5_2_config(), state);

    state
}

#[field(bn254)]
pub fn x5_3(mut state: [Field; 3]) -> [Field; 3] {
    state = permute(consts::x5_3_config(), state);

    state
}

#[field(bn254)]
pub fn x5_4(mut state: [Field; 4]) -> [Field; 4] {
    state = permute(consts::x5_4_config(), state);

    state
}

// * reason: Unused large constants exceed Lean elaboration limits. Restrict the dependency closure.
// equivalence argument: The entries only reach fixed input lengths 1, 2 and 3. No removed item is referenced.

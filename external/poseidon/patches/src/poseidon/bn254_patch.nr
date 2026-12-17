// Instantiations of Poseidon constants, permutations and sponge for prime field of the same order as BN254
pub mod perm;
pub mod consts;

// * reason: Unused large constants exceed Lean elaboration limits. Restrict the dependency closure.
// equivalence argument: The entries only reach fixed input lengths 1, 2 and 3. No removed item is referenced.

// Various instances of the Poseidon hash function
// Consistent with Circom's implementation
#[no_predicates]
pub fn hash_1(input: [Field; 1]) -> Field {
    let mut state = [0; 2];
    for i in 0..input.len() {
        state[i + 1] = input[i];
    }

    perm::x5_2(state)[0]
}

#[no_predicates]
pub fn hash_2(input: [Field; 2]) -> Field {
    let mut state = [0; 3];
    for i in 0..input.len() {
        state[i + 1] = input[i];
    }

    perm::x5_3(state)[0]
}

#[no_predicates]
pub fn hash_3(input: [Field; 3]) -> Field {
    let mut state = [0; 4];
    for i in 0..input.len() {
        state[i + 1] = input[i];
    }

    perm::x5_4(state)[0]
}

// * reason: Unused large constants exceed Lean elaboration limits. Restrict the dependency closure.
// equivalence argument: The entries only reach fixed input lengths 1, 2 and 3. No removed item is referenced.

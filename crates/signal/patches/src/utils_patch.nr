// * reason: The pinned standard library moved Poseidon to a separate package.
// equivalence argument: The referenced BN254 hash code and parameters agree with Noir 1fa0dd95.
use poseidon::poseidon::bn254::hash_2;

use crate::DEPTH;

pub fn compute_merkle_root(leaf: Field, path_indices: [Field; DEPTH], siblings: [Field; DEPTH]) -> Field {
    let n = siblings.len();
    let mut current = leaf;

    for i in 0..n {
        let is_right = (path_indices[i] == 1) as bool;
        let nodes = [current, siblings[i]];
        // * reason: The pinned frontend requires u32 indices.
        // equivalence argument: Both casts of the Boolean give 0 or 1, so the index and its complement are identical.
        let (hash_left, hash_right) = (nodes[is_right as u32], nodes[1 - is_right as u32]);
        current = hash_2([hash_left, hash_right]);
    };

    current
}

pub fn less_than(message_id: Field, limit: Field) {
    let message_id: u32 = message_id as u32;
    let limit: u32 = limit as u32;

    assert(message_id < limit, "Value exceeds the maximum allowed");
}
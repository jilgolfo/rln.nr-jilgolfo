pub mod poseidon;
// * reason: Unused large constants exceed Lean elaboration limits. Restrict the dependency closure.
// equivalence argument: The entries only reach fixed input lengths 1, 2 and 3. No removed item is referenced.

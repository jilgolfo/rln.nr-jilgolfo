import shared_proof_support.Ideal
import crates.withdraw.proofs.satisfiability.Candidate
namespace RLN.Withdraw
theorem honest : S publicValues witness := by native_decide
end RLN.Withdraw

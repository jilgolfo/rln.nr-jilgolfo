import shared_proof_support.Contracts
import crates.withdraw.proofs.property_1.Assignments
open Lampe
namespace RLN.Withdraw
set_option maxHeartbeats 3000000
set_option maxRecDepth 8192
theorem uniqueMain : Unique env «withdraw-0.0.0::main» := by rfl
end RLN.Withdraw

import shared_proof_support.Observation
import crates.signal.proofs.property_1.Assignments
open Lampe
namespace RLN.Signal
set_option maxHeartbeats 3000000
set_option maxRecDepth 8192
variable {s : S}

theorem uniqueMain : Unique env «signal-0.0.0::main» := by rfl
theorem uniqueLess : Unique env «signal-0.0.0::utils::less_than» := by rfl
theorem uniqueRoot : Unique env «signal-0.0.0::utils::compute_merkle_root» := by rfl

end RLN.Signal

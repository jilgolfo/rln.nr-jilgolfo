# Propositions for withdraw

## Proposition index

For `withdraw::main` at v001, every row quantifies all public assignments x and private assignments w. The [specification](SPECIFICATION.md#10-circuit-statement) defines S and R. Local traces describe the indicated step. Joint acceptance uses one compatible execution.

**Satisfiability.** An assignment exists with a successful return and all public values fixed as shown in the proof. [Case analysis](../proofs/satisfiability/TRUSTBOUNDARY.md#case-analysis)

### Soundness propositions

| No. | Proposition | Specification | Subcircuit | Status | Trust boundary |
| ---: | --- | --- | --- | --- | --- |
| P1.1 | **The recipient has no 160-bit check**<br>$`R(x,w)\Rightarrow`$<br>$`[A]\lt2^{160}`$ | Recipient encoding (P_1) | main | disproven | [Case analysis](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis) |
| P2.1 | **Identity commitment**<br>$`R(x,w)\Rightarrow`$<br>$`C=H_1(s)`$<br>Assumes `Unary` for Poseidon. | Identity commitment (P_2) | main | verified (logical assumptions) | [Case analysis](../proofs/property_2/TRUSTBOUNDARY.md#case-analysis) |
| P-shared.1 | **The recipient has no 160-bit check**<br>$`R(x,w)\Rightarrow`$<br>$`S(x,w)`$ | Recipient encoding (P_1)<br>Identity commitment (P_2) | main | disproven | [Case analysis](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) |

### Completeness propositions

| No. | Proposition | Specification | Subcircuit | Status | Trust boundary |
| ---: | --- | --- | --- | --- | --- |
| Q1.1 | **Recipient encoding**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;A(t)=A\land [A]\lt2^{160}`$ | Recipient encoding (Q_1) | main | verified | [Case analysis](../proofs/property_4/TRUSTBOUNDARY.md#case-analysis) |
| Q2.1 | **Identity commitment**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;C(t)=H_1(s)=C`$<br>Assumes `Unary` for Poseidon. | Identity commitment (Q_2) | main | verified (logical assumptions) | [Case analysis](../proofs/property_5/TRUSTBOUNDARY.md#case-analysis) |
| Q-shared.1 | **Composition**<br>$`S(x,w)\Rightarrow`$<br>$`R(x,w)`$<br>Assumes `Unary` for Poseidon. | Recipient encoding (Q_1)<br>Identity commitment (Q_2) | main | verified (logical assumptions) | [Case analysis](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) |

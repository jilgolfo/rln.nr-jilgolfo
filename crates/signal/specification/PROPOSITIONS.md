# Propositions for signal

## Proposition index

For `signal::main` at v001, every row quantifies all public assignments x and private assignments w. The [specification](SPECIFICATION.md#10-circuit-statement) defines S and R. Local traces describe the indicated step. Joint acceptance uses one compatible execution.

**Satisfiability.** An assignment exists with a successful return and all public values fixed as shown in the proof. [Case analysis](../proofs/satisfiability/TRUSTBOUNDARY.md#case-analysis)

### Soundness propositions

| No. | Proposition | Specification | Subcircuit | Status | Trust boundary |
| ---: | --- | --- | --- | --- | --- |
| P1.1 | **The comparison discards high bits**<br>$`R(x,w)\Rightarrow`$<br>$`0\le [m]\lt [L]\lt 2^{32}`$ | Counter range (P_1) | main<br>less_than | disproven | [Case analysis](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis) |
| P2.1 | **Path directions need no bit encoding**<br>$`R(x,w)\Rightarrow`$<br>$`\forall i\lt16,\ d_i\in\{0,1\}`$ | Binary path (P_2) | main<br>compute_merkle_root | disproven | [Case analysis](../proofs/property_2/TRUSTBOUNDARY.md#case-analysis) |
| P3.1 | **Rate commitment and root**<br>$`R(x,w)\Rightarrow`$<br>$`B(d)\Rightarrow r=z_{16}`$<br>Assumes `Hashes` for Poseidon. | Rate commitment and root (P_3) | main<br>compute_merkle_root | verified (logical assumptions) | [Case analysis](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) |
| P4.1 | **Share**<br>$`R(x,w)\Rightarrow`$<br>$`y=s+H_3(s,e,m)u`$<br>Assumes `Hashes` for Poseidon. | Share (P_4) | main | verified (logical assumptions) | [Case analysis](../proofs/property_4/TRUSTBOUNDARY.md#case-analysis) |
| P5.1 | **Nullifier**<br>$`R(x,w)\Rightarrow`$<br>$`n=H_1(H_3(s,e,m))`$<br>Assumes `Hashes` for Poseidon. | Nullifier (P_5) | main | verified (logical assumptions) | [Case analysis](../proofs/property_5/TRUSTBOUNDARY.md#case-analysis) |
| P-shared.1 | **The comparison discards high bits**<br>$`R(x,w)\Rightarrow`$<br>$`S(x,w)`$ | Counter range (P_1)<br>Binary path (P_2)<br>Rate commitment and root (P_3)<br>Share (P_4)<br>Nullifier (P_5) | main | disproven | [Case analysis](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) |

### Completeness propositions

| No. | Proposition | Specification | Subcircuit | Status | Trust boundary |
| ---: | --- | --- | --- | --- | --- |
| Q1.1 | **Counter range**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;[m]_{32}=[m]\land [L]_{32}=[L]\land [m]_{32}\lt [L]_{32}`$ | Counter range (Q_1) | main<br>less_than | verified | [Case analysis](../proofs/property_7/TRUSTBOUNDARY.md#case-analysis) |
| Q2.1 | **Binary path**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;\forall i\lt16,\ j_i(t)=[d_i]\land j_i(t)\in\{0,1\}`$ | Binary path (Q_2) | main<br>compute_merkle_root | verified | [Case analysis](../proofs/property_8/TRUSTBOUNDARY.md#case-analysis) |
| Q3.1 | **Rate commitment and root**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;z_0(t)=H_2(H_1(s),L)\land (\forall i\lt16,\ z_{i+1}(t)=M(z_i(t),b_i,j_i(t)))\land z_{16}(t)=r`$<br>Assumes `Hashes` for Poseidon. | Rate commitment and root (Q_3) | main<br>compute_merkle_root | verified (logical assumptions) | [Case analysis](../proofs/property_9/TRUSTBOUNDARY.md#case-analysis) |
| Q4.1 | **Share**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;a(t)=H_3(s,e,m)\land y=s+a(t)u`$<br>Assumes `Hashes` for Poseidon. | Share (Q_4) | main | verified (logical assumptions) | [Case analysis](../proofs/property_10/TRUSTBOUNDARY.md#case-analysis) |
| Q5.1 | **Nullifier**<br>$`S(x,w)\Rightarrow`$<br>$`\exists t,\;n=H_1(a(t))`$<br>Assumes `Hashes` for Poseidon. | Nullifier (Q_5) | main | verified (logical assumptions) | [Case analysis](../proofs/property_11/TRUSTBOUNDARY.md#case-analysis) |
| Q-shared.1 | **Composition**<br>$`S(x,w)\Rightarrow`$<br>$`R(x,w)`$<br>Assumes `Hashes` for Poseidon. | Counter range (Q_1)<br>Binary path (Q_2)<br>Rate commitment and root (Q_3)<br>Share (Q_4)<br>Nullifier (Q_5) | main | verified (logical assumptions) | [Case analysis](../proofs/property_12/TRUSTBOUNDARY.md#case-analysis) |

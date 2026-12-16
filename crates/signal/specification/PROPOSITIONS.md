# Propositions for signal

## Proposition index

These statements concern the generated main entry in v001 on BN254. Every implication quantifies over all public and private ABI assignments. R requires a successful call with the given return. S is the ideal relation. H denotes the specified field hash. Local completeness predicates use one common execution in the composition.

**Satisfiability.** The entry has a successful assignment with a limit of one and all other arguments zero. Lean supplies the return. [Case analysis](../proofs/satisfiability/TRUSTBOUNDARY.md#case-analysis)

### Soundness propositions

| No. | Proposition | Specification | Subcircuit | Status | Trust boundary |
| ---: | --- | --- | --- | --- | --- |
| P1.1 | **The ID need not be below the limit**<br>$`R(x,w)\Rightarrow [j]\lt[L]`$ | Counter range (P_1) | `less_than` | disproven | [Case analysis](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis) |
| P1.2 | **The limit need not fit 32 bits**<br>$`R(x,w)\Rightarrow [L]\lt2^{32}`$ | Counter range (P_1) | `less_than` | disproven | [Case analysis](../proofs/property_2/TRUSTBOUNDARY.md#case-analysis) |
| P2.1 | **The direction field need not be a bit**<br>$`R(x,w)\Rightarrow \forall i\lt16,\ b_i\in\{0,1\}`$ | Binary path (P_2) | `compute_merkle_root` | disproven | [Case analysis](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) |
| P3.1 | **Leaf and sixteen ordered node hashes**<br>$`R(x,w)\Rightarrow R_o=r_{16}`$<br>Assumes `RLN.Contracts`. | Membership root (P_3) | `main` | verified (logical assumptions) | [Case analysis](../proofs/property_4/TRUSTBOUNDARY.md#case-analysis) |
| P4.1 | **Slope and share**<br>$`R(x,w)\Rightarrow Y=s+H_3(s,E,j)X`$<br>Assumes `RLN.Contracts`. | Polynomial share (P_4) | `main` | verified (logical assumptions) | [Case analysis](../proofs/property_5/TRUSTBOUNDARY.md#case-analysis) |
| P5.1 | **Nullifier**<br>$`R(x,w)\Rightarrow N=H_1(H_3(s,E,j))`$<br>Assumes `RLN.Contracts`. | Internal nullifier (P_5) | `main` | verified (logical assumptions) | [Case analysis](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) |
| P-shared.1 | **The full signal specification fails on an accepted counter outside its assigned slots.**<br>$`R(x,w)\Rightarrow S(x,w)`$ | Counter range (P_1) · Binary path (P_2) · Membership root (P_3) · Polynomial share (P_4) · Internal nullifier (P_5) | `main` | disproven | [Case analysis](../proofs/property_7/TRUSTBOUNDARY.md#case-analysis) |

### Completeness propositions

| No. | Proposition | Specification | Subcircuit | Status | Trust boundary |
| ---: | --- | --- | --- | --- | --- |
| Q1.1 | **Exact comparison**<br>$`S(x,w)\Rightarrow \exists t,\ j_t=[j]\lt L_t=[L]`$ | Counter range (Q_1) | `less_than` | verified | [Case analysis](../proofs/property_8/TRUSTBOUNDARY.md#case-analysis) |
| Q2.1 | **Exact selectors**<br>$`S(x,w)\Rightarrow \exists t,\ \forall i\lt16,\ d_{t,i}=[b_i]`$ | Binary path (Q_2) | `compute_merkle_root` | verified | [Case analysis](../proofs/property_9/TRUSTBOUNDARY.md#case-analysis) |
| Q3.1 | **Leaf and node calls**<br>$`S(x,w)\Rightarrow \exists t,\ c_t=c,\ \forall i\le16,\ r_{t,i}=r_i,\ R_o=r_{t,16}`$<br>Assumes `RLN.Contracts`. | Membership root (Q_3) | `main` | verified (logical assumptions) | [Case analysis](../proofs/property_10/TRUSTBOUNDARY.md#case-analysis) |
| Q4.1 | **Slope call and share**<br>$`S(x,w)\Rightarrow \exists t,\ a_t=H_3(s,E,j),\ Y=s+a_tX`$<br>Assumes `RLN.Contracts`. | Polynomial share (Q_4) | `main` | verified (logical assumptions) | [Case analysis](../proofs/property_11/TRUSTBOUNDARY.md#case-analysis) |
| Q5.1 | **Hash the same slope**<br>$`S(x,w)\Rightarrow \exists t,\ a_t=a,\ N=H_1(a_t)`$<br>Assumes `RLN.Contracts`. | Internal nullifier (Q_5) | `main` | verified (logical assumptions) | [Case analysis](../proofs/property_12/TRUSTBOUNDARY.md#case-analysis) |
| Q-shared.1 | **Full assignment completeness**<br>$`S(x,w)\Rightarrow R(x,w)`$<br>Assumes `RLN.Contracts`. | Counter range (Q_1) · Binary path (Q_2) · Membership root (Q_3) · Polynomial share (Q_4) · Internal nullifier (Q_5) | `main` | verified (logical assumptions) | [Case analysis](../proofs/property_13/TRUSTBOUNDARY.md#case-analysis) |

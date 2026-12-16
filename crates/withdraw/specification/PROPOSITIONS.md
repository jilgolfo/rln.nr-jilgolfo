# Propositions for withdraw

## Proposition index

These statements concern the generated main entry in v001 on BN254. Every implication quantifies over all public and private ABI assignments. R requires a successful call with the given return. S is the ideal relation. H denotes the specified field hash. Local completeness predicates use one common execution in the composition.

**Satisfiability.** The entry has a successful assignment with both arguments zero. Lean supplies the return. [Case analysis](../proofs/satisfiability/TRUSTBOUNDARY.md#case-analysis)

### Soundness propositions

| No. | Proposition | Specification | Subcircuit | Status | Trust boundary |
| ---: | --- | --- | --- | --- | --- |
| P1.1 | **The recipient field need not fit 160 bits**<br>$`R(x,w)\Rightarrow [A]\lt2^{160}`$ | Recipient encoding (P_1) | `main` | disproven | [Case analysis](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis) |
| P2.1 | **Commitment for every address**<br>$`R(x,w)\Rightarrow C=H_1(s)`$<br>Assumes `RLN.Contract1`. | Identity commitment (P_2) | `main` | verified (logical assumptions) | [Case analysis](../proofs/property_2/TRUSTBOUNDARY.md#case-analysis) |
| P-shared.1 | **The complete withdrawal specification fails on a public field outside the agent-selected recipient range.**<br>$`R(x,w)\Rightarrow S(x,w)`$ | Recipient encoding (P_1) · Identity commitment (P_2) | `main` | disproven | [Case analysis](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) |

### Completeness propositions

| No. | Proposition | Specification | Subcircuit | Status | Trust boundary |
| ---: | --- | --- | --- | --- | --- |
| Q1.1 | **Supply the canonical address**<br>$`S(x,w)\Rightarrow \exists t,\ A_t=A,\ [A_t]\lt2^{160}`$ | Recipient encoding (Q_1) | `main` | verified | [Case analysis](../proofs/property_4/TRUSTBOUNDARY.md#case-analysis) |
| Q2.1 | **Compute the commitment**<br>$`S(x,w)\Rightarrow \exists t,\ c_t=H_1(s)=C`$<br>Assumes `RLN.Contract1`. | Identity commitment (Q_2) | `main` | verified (logical assumptions) | [Case analysis](../proofs/property_5/TRUSTBOUNDARY.md#case-analysis) |
| Q-shared.1 | **Full assignment completeness**<br>$`S(x,w)\Rightarrow R(x,w)`$<br>Assumes `RLN.Contract1`. | Recipient encoding (Q_1) · Identity commitment (Q_2) | `main` | verified (logical assumptions) | [Case analysis](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) |

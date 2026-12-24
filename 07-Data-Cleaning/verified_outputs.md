# Day 6 verified outputs

Executed with SQL Server 2025 Express (17.0.1000.7) and `sqlcmd` using [validate.ps1](validate.ps1). The 15 annotated examples, 30 separate solutions and five case reports all returned result sets. Setup and the four assertion groups are separate from the 50-query total. Assertions checked replay removal, scope and exclusions, payment KPIs, and text normalization.

| Report | Observed result |
| --- | --- |
| Quality reconciliation | 18 deliveries, 17 canonical attempts, 1 replay, 4 exclusions, 13 eligible attempts |
| Attempt performance | 12 decisions, 8 approvals, 66.67% |
| Channel performance | POS 4/5 (80.00%), unknown 1/1 (100.00%), web 3/6 (50.00%) |
| Transaction outcomes | 11 decided, 8 approved, 72.73% |
| Customer and guest volume | C02 €190.00, C01 €165.00, C03 €90.00, C05 €90.00, Guest €25.00 |

The approved amount reconciles to €560.00. The known-identity share is €535.00 and the guest share is €25.00. A07 had invalid amount text, A11 carried GBP, A14 had a negative amount and A15 lacked an amount. Repeat approval exercise 22 returned C01, C02 and C05 with two transactions each. Exercise 30 returned 8 approved, 4 declined, 1 pending, 0 unknown and a zero reconciliation residual.

Run the validator to reproduce the full output. The independent assessment remains pending.

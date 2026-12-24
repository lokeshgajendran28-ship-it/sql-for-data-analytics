# Case study · Irish merchant payment performance

**Synthetic data.** Harbour Market Payments is a fictional reporting scenario for 1–5 December 2026. All payment and customer identifiers are invented. The sample models online and point-of-sale authorizations for analytics practice. It does not represent Global Payments or any real merchant.

A merchant operations manager needs a scorecard that distinguishes approval performance from feed quality and provides a customer view of approved activity. The [seed and cleaning logic](setup.sql) and [five SQL reports](case_study.sql) are reproducible.

| KPI | Definition | SQL Server result |
| --- | --- | ---: |
| Delivery reconciliation | Deliveries minus replay rows | 18 − 1 = 17 canonical attempts |
| EUR reporting population | Positive parsed EUR attempts | 13 eligible, 4 excluded |
| Attempt approval rate | Eligible approvals ÷ eligible decisions | 8 / 12 = 66.67% |
| Transaction success rate | Approved eligible transactions ÷ decided eligible transactions | 8 / 11 = 72.73% |
| Approved EUR volume | Eligible approved attempt amounts | €560.00 |
| Identified customer reach | Distinct known customer IDs with eligible approvals | 4 |
| Guest approved volume | Eligible approved amount with missing customer ID | €25.00 (4.46%) |

### Findings and actions

- **Payment operations.** Web approved 3 of 6 decisions, compared with 4 of 5 for point of sale. The unknown channel approved 1 of 1. Review web decline reason codes and compare like-for-like merchant and time segments over a larger period before changing payment rules. Track the missing channel separately.
- **Retry reporting.** T02 declined on its first attempt and approved on its second. Publish both rates with their denominators. Track recovered transactions separately and use the case to check that a retry does not collapse into the replay-removal rule.
- **Customer activity.** C02 led eligible approved volume at €190 across two transactions. C01, C02 and C05 each had two approved transactions. Keep the €25 guest payment in volume and omit it from identified reach and repeat-activity measures. Review customer match coverage before drawing retention conclusions.
- **Data quality.** The EUR scorecard excludes one malformed amount, one missing amount, one negative authorization and one GBP attempt. Set up separate alerts for amount errors and unknown statuses. Route valid non-EUR activity to currency-specific reporting and review negative amounts against the source event contract.

The feed has no decline reasons, settlement records or longer-term customer history. The observed channel gap and customer ranking are descriptive results for the fixtures. Neither establishes a cause, a benchmark or a retention trend.

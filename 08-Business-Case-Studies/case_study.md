# December retail close

- `#case_orders` contains one row per order. Use order date and fulfilled status for commercial sales.
- `#case_lines` contains one row per product line. Sales are units multiplied by unit price.
- `#case_payments` contains one row per payment event. Capture and refund amounts are positive integer euro cents. Subtract refunds in cash reports, and omit authorizations because they only reserve funds.
- `#case_facts` contains one row per order, with captures and refunds through 31 December 2026. Setup sums lines and events separately before joining, so a split payment does not multiply sales lines.

Order and event dates use fixed-width ISO calendar dates. December includes 1 December and excludes 1 January. A missing customer ID means a guest sale. Returning-customer labels are based on the November history in this sample.

| December close check | Result |
| --- | ---: |
| December fulfilled sales by order date | €242.00 |
| December ledger net cash by event date | €243.00 |
| Matched ledger net cash through December, including November | €295.00 |
| Unmatched ledger net cash through December | €8.00 |
| Reconciled ledger net cash through December | €303.00 |

Finance should investigate the €8 unmatched capture. A November order collected €30 in December, and another November order posted a €10 refund in December. Event timing and unmatched cash contribute to differences between cash and sales reports. The January refund belongs to the January cash report. Settlement fees and bank deposits are outside the sample.

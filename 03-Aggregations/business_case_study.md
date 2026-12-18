# Harbour Home & Trail · Retail sales review

Harbour Home & Trail is a fictional Irish retailer selling household and outdoor products. The operations manager needs a January–May 2026 scorecard for revenue, order activity and data quality. The sample includes a replayed import, two legitimate equal-value lines, unknown customer and region values, and an order with missing detail.

## Reporting rules

- An order is one order header. A line is one canonical line ID. A raw import may repeat an existing line ID. Keep the earliest import for each line ID under this feed's replay rule.
- Count all order statuses in total volume. Recognise net sales only for completed orders. Line net is quantity times unit price less line discount in euros. Missing discounts mean zero under the feed contract. Tax, shipping, returns and margin are outside this dataset.
- Calculate AOV as recognised revenue divided by the completed order count. Reconcile detail coverage before publishing. Report AOV as NULL for months with zero completed orders.
- Use the reporting calendar for all five months. Measure growth against the previous calendar month. A missing or zero baseline gives NULL growth.
- Keep unknown region and customer values visible so their revenue contributes to the total. The unknown customer row is a bucket for unmatched identity.

## Reports

| Report | Question | Output |
| --- | --- | --- |
| C01 | What were monthly revenue, total orders, completed orders and AOV? | [Monthly scorecard](verified_outputs.md#c01) |
| C02 | Which categories earned the most? | [Category sales](verified_outputs.md#c02) |
| C03 | Which products led on revenue, and how many units did they sell? | [Product performance](verified_outputs.md#c03) |
| C04 | How much did each customer spend? | [Customer spending](verified_outputs.md#c04) |
| C05 | How did the regions perform? | [Regional performance](verified_outputs.md#c05) |
| C06 | How did revenue change month to month? | [Monthly growth](verified_outputs.md#c06) |
| C07 | What issues are in the feed, and do line and order totals agree? | [Data quality and reconciliation](verified_outputs.md#c07) |

## Findings

- Seven of 12 orders completed, generating €655.00 at an overall AOV of €93.57. April led with €290.00 from two completed orders. February brought in €220.00, up 51.72% from January's €145.00.
- March had a cancelled order and zero revenue. April's growth is undefined because March is the baseline. May had no orders.
- Home earned €350.00 and Outdoors earned €305.00. Shelf led product revenue at €230.00. Insulated Bottle led unit volume with seven units.
- Customer 2 spent €290.00 across two completed orders. West brought in €340.00, East €295.00 and the unknown-region order €20.00.
- Seventeen imports became 16 canonical lines after one replay was removed. One pending order had no line detail. One completed order lacked both a customer ID and a region. Completed line and order totals both came to €655.00.

The retailer can investigate the missing pending-order lines and the completed order's missing dimensions with the source team. The dataset contains seven completed orders across five months, so month-to-month changes describe this feed and provide limited evidence for a demand forecast.

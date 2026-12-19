# Retail case study · Harbour Home & Trail

The retail team needs a completed-sales review covering January through May 2026. Use deduplicated line revenue after line discounts, and count each order once in order-level reports. The customer roster includes two people with no order history. Guest revenue belongs in overall sales and the unknown order region. It is excluded from registered-customer spend. Product averages include the full catalogue, and the calendar keeps months with no completed orders.

| Report | Finding |
| --- | --- |
| C01 · Customer spend | Niall (€290), Aoife (€215) and Lisa (€130) are above the registered-customer average (€105.83). |
| C02 · Product performance | Shelf (€230) beats the Home average (€175), and Daypack (€170) beats the Outdoors average (€152.50). |
| C03 · No orders | Sean and Eimear have never placed an order. Priya has orders and zero completed spend. |
| C04 · Monthly revenue | January €145, February €220, March €0, April €290 and May €0. April has a zero baseline, so percentage growth is NULL. |
| C05 · Segmentation | Two customers are High (€200 or more), one is Active (positive spend under €200), and three have no completed spend. |
| C06 · Regional performance | West led with €340, East contributed €295 and the unknown region contributed €20. These total €655. |

The €20 unknown-region amount came from a guest order. Use order region for the sales report because it describes the transaction. Home region is available for customer analysis.

Run the six reports in [case_study.sql](case_study.sql) and compare the results with the [SQL Server output](verified_outputs.md).

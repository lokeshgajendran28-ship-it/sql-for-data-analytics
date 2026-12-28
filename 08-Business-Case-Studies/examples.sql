-- 01. Check order grain
-- Compare the row count with the distinct order count before trusting the order fact table.
SELECT COUNT(*) AS fact_rows, COUNT(DISTINCT order_id) AS unique_orders FROM #case_facts;
GO

-- 02. Check split captures
-- Count capture events per order through December. A split payment should still belong to one order.
SELECT order_id, COUNT(*) AS capture_events, SUM(cents) AS captured_cents
FROM #case_payments WHERE event_type = 'Capture' AND event_day < '2027-01-01'
GROUP BY order_id HAVING COUNT(*) > 1 ORDER BY order_id;
GO

-- 03. Trace an order from sale to cash
-- Show how order 101's two sales lines and two captures reconcile on a single row.
SELECT order_id, sales_cents, captured_cents, refunded_cents,
       captured_cents - refunded_cents AS net_cash_cents
FROM #case_facts WHERE order_id = 101;
GO

-- 04. Report daily fulfilled sales
-- Use order date for the commercial report and count each fulfilled order once.
SELECT order_day, COUNT(*) AS fulfilled_orders, SUM(sales_cents) AS sales_cents
FROM #case_facts WHERE status = 'Fulfilled'
GROUP BY order_day ORDER BY order_day;
GO

-- 05. Report daily net cash
-- Use the payment event date for the cash report. Authorizations contribute no cash.
SELECT event_day,
       SUM(CASE WHEN event_type = 'Capture' THEN cents ELSE -cents END) AS net_cash_cents
FROM #case_payments
WHERE event_type IN ('Capture', 'Refund') AND event_day < '2027-01-01'
GROUP BY event_day ORDER BY event_day;
GO

-- 06. Compare December sales and cash
-- Put two December measures side by side. Cash includes late collections and refunds for earlier orders.
SELECT
    (SELECT SUM(sales_cents) FROM #case_facts
     WHERE status = 'Fulfilled' AND order_day >= '2026-12-01' AND order_day < '2027-01-01') AS sales_cents,
    (SELECT SUM(CASE WHEN event_type = 'Capture' THEN cents ELSE -cents END) FROM #case_payments
     WHERE event_type IN ('Capture', 'Refund') AND event_day >= '2026-12-01' AND event_day < '2027-01-01') AS cash_cents;
GO

-- 07. Find unpaid and underpaid fulfilled orders
-- Compare gross captures with fulfilled sales. Refunds have their own explanation and should be reviewed separately.
SELECT order_id, sales_cents, captured_cents,
       sales_cents - captured_cents AS capture_shortfall_cents
FROM #case_facts WHERE status = 'Fulfilled' AND captured_cents < sales_cents
ORDER BY order_id;
GO

-- 08. Find refunds on fulfilled orders
-- Give support a list of fulfilled orders with refunds through December so they can check return reasons.
SELECT order_id, captured_cents, refunded_cents
FROM #case_facts WHERE status = 'Fulfilled' AND refunded_cents > 0 ORDER BY order_id;
GO

-- 09. Check cancelled order cash
-- A cancelled order should have no retained cash after its refund. Show the balance for review.
SELECT order_id, captured_cents, refunded_cents,
       captured_cents - refunded_cents AS retained_cents
FROM #case_facts WHERE status = 'Cancelled' ORDER BY order_id;
GO

-- 10. Route unmatched payment events
-- Send payment events with no order to a matching queue. Keep them in the cash ledger.
SELECT p.event_id, p.order_id, p.cents
FROM #case_payments AS p LEFT JOIN #case_orders AS o ON o.order_id = p.order_id
WHERE o.order_id IS NULL AND p.event_day < '2027-01-01' ORDER BY p.event_id;
GO

-- 11. Break down category contribution
-- Use line values for category reporting. One order can contribute to more than one category.
SELECT l.category, SUM(l.units) AS units, SUM(l.units * l.unit_cents) AS sales_cents
FROM #case_lines AS l JOIN #case_orders AS o ON o.order_id = l.order_id
WHERE o.status = 'Fulfilled' GROUP BY l.category ORDER BY l.category;
GO

-- 12. Separate guest and known sales
-- Keep guest sales in the commercial report while making customer coverage visible.
SELECT CASE WHEN customer_id IS NULL THEN 'Guest' ELSE 'Known' END AS customer_group,
       COUNT(*) AS orders, SUM(sales_cents) AS sales_cents
FROM #case_facts WHERE status = 'Fulfilled'
GROUP BY CASE WHEN customer_id IS NULL THEN 'Guest' ELSE 'Known' END ORDER BY customer_group;
GO

-- 13. Identify returning December customers
-- A known customer who ordered in December and had a November fulfilled order is returning within this sample.
SELECT DISTINCT d.customer_id FROM #case_facts AS d
WHERE d.customer_id IS NOT NULL AND d.status = 'Fulfilled'
  AND d.order_day >= '2026-12-01' AND d.order_day < '2027-01-01'
  AND EXISTS (SELECT 1 FROM #case_facts AS n WHERE n.customer_id = d.customer_id
      AND n.status = 'Fulfilled' AND n.order_day < '2026-12-01') ORDER BY d.customer_id;
GO

-- 14. Compare channel capture coverage
-- Divide captured cents by sales cents for fulfilled orders. A channel can exceed 100 percent if it overcollects.
SELECT channel, SUM(captured_cents) AS captured_cents, SUM(sales_cents) AS sales_cents,
       ROUND(100.0 * SUM(captured_cents) / NULLIF(SUM(sales_cents), 0), 2) AS capture_pct
FROM #case_facts WHERE status = 'Fulfilled' GROUP BY channel ORDER BY channel;
GO

-- 15. Reconcile the cash ledger
-- Match order-level net cash to the payment ledger by adding events that have no matching order.
WITH unmatched AS (
    SELECT SUM(CASE WHEN p.event_type = 'Capture' THEN p.cents ELSE -p.cents END) AS net_cents
    FROM #case_payments AS p LEFT JOIN #case_orders AS o ON o.order_id = p.order_id
    WHERE o.order_id IS NULL AND p.event_type IN ('Capture', 'Refund') AND p.event_day < '2027-01-01'
), matched AS (
    SELECT SUM(captured_cents - refunded_cents) AS net_cents FROM #case_facts
)
SELECT matched.net_cents AS matched_cents, COALESCE(unmatched.net_cents, 0) AS unmatched_cents,
       matched.net_cents + COALESCE(unmatched.net_cents, 0) AS reconciled_cents
FROM matched CROSS JOIN unmatched;

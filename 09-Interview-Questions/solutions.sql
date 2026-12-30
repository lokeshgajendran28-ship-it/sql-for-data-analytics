-- 01. Audit a dashboard label
-- Group by the two fields named in the output.
SELECT channel, status, COUNT(*) AS order_count FROM #case_orders
WHERE order_day >= '2026-12-01' AND order_day < '2027-01-01'
GROUP BY channel, status ORDER BY channel, status;
GO

-- 02. Keep orders with no refund
-- Put the event filters in the join and count the event identifier.
SELECT o.order_id, COUNT(p.event_id) AS refund_events FROM #case_orders AS o
LEFT JOIN #case_payments AS p ON p.order_id = o.order_id
    AND p.event_type = 'Refund' AND p.event_day < '2027-01-01'
WHERE o.order_id IN (102, 109, 110)
GROUP BY o.order_id ORDER BY o.order_id;
GO

-- 03. Audit equal-value sales lines
-- Line revenue includes all units. The distinct price list drops quantities and repeated price points.
SELECT COUNT(*) AS line_count, SUM(units * unit_cents) AS sales_cents,
       SUM(DISTINCT unit_cents) AS distinct_price_cents
FROM #case_lines WHERE order_id IN (101, 106, 109);
GO

-- 04. Build a December cash coverage metric
-- Sum both amounts within each channel before dividing.
SELECT channel, ROUND(100.0 * SUM(captured_cents) / NULLIF(SUM(sales_cents), 0), 2) AS capture_pct
FROM #case_facts WHERE status = 'Fulfilled' AND order_day >= '2026-12-01' AND order_day < '2027-01-01'
GROUP BY channel ORDER BY channel;
GO

-- 05. Find customers without fulfilled Web orders
-- Look for the absence of a matching fulfilled Web row for each known customer.
SELECT DISTINCT o.customer_id FROM #case_orders AS o
WHERE o.customer_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM #case_orders AS w WHERE w.customer_id = o.customer_id AND w.channel = 'Web' AND w.status = 'Fulfilled'
)
ORDER BY o.customer_id;
GO

-- 06. Explain guest order counts
-- Each count answers a different question. One customer can place several orders.
SELECT channel, COUNT(*) AS all_orders, COUNT(customer_id) AS identified_orders,
       COUNT(DISTINCT customer_id) AS known_customers
FROM #case_facts WHERE status = 'Fulfilled'
GROUP BY channel ORDER BY channel;

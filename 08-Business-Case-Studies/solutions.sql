-- 01. Count December sales by channel
-- Filter by the order date and fulfilled status before grouping by sales channel.
SELECT channel, COUNT(*) AS fulfilled_orders, SUM(sales_cents) AS sales_cents
FROM #case_facts WHERE status = 'Fulfilled' AND order_day >= '2026-12-01' AND order_day < '2027-01-01'
GROUP BY channel ORDER BY channel;
GO

-- 02. Find overcaptured orders
-- Subtract sales cents from captures only after filtering to overcaptured fulfilled orders.
SELECT order_id, captured_cents - sales_cents AS excess_cents
FROM #case_facts WHERE status = 'Fulfilled' AND captured_cents > sales_cents ORDER BY order_id;
GO

-- 03. List authorization-only pending orders
-- Use EXISTS so multiple authorizations cannot multiply an order in the result.
SELECT f.order_id FROM #case_facts AS f WHERE f.status = 'Pending' AND f.captured_cents = 0
AND EXISTS (SELECT 1 FROM #case_payments AS p WHERE p.order_id = f.order_id
    AND p.event_type = 'Authorize' AND p.event_day < '2027-01-01') ORDER BY f.order_id;
GO

-- 04. Find late captures
-- Join by order ID and filter both date ranges so only late December collections contribute.
SELECT o.order_id, SUM(p.cents) AS late_capture_cents FROM #case_orders AS o
JOIN #case_payments AS p ON p.order_id = o.order_id
WHERE o.order_day >= '2026-11-01' AND o.order_day < '2026-12-01' AND p.event_type = 'Capture'
AND p.event_day >= '2026-12-01' AND p.event_day < '2027-01-01'
GROUP BY o.order_id ORDER BY o.order_id;
GO

-- 05. List post-close refunds
-- Filter on the refund event date to keep January cash outside the December close.
SELECT o.order_id, SUM(p.cents) AS refund_cents FROM #case_orders AS o
JOIN #case_payments AS p ON p.order_id = o.order_id
WHERE o.order_day < '2027-01-01' AND p.event_type = 'Refund'
AND p.event_day >= '2027-01-01' AND p.event_day < '2027-02-01'
GROUP BY o.order_id ORDER BY o.order_id;
GO

-- 06. Find repeat December buyers
-- Group identified fulfilled buyers and use HAVING to keep customers with at least two orders.
SELECT customer_id, COUNT(*) AS fulfilled_orders FROM #case_facts
WHERE status = 'Fulfilled' AND customer_id IS NOT NULL
AND order_day >= '2026-12-01' AND order_day < '2027-01-01'
GROUP BY customer_id HAVING COUNT(*) >= 2 ORDER BY customer_id;
GO

-- 07. Find mixed-category baskets
-- Count distinct categories because a basket may contain more than one line in a category.
SELECT o.order_id, COUNT(DISTINCT l.category) AS category_count FROM #case_orders AS o
JOIN #case_lines AS l ON l.order_id = o.order_id WHERE o.status = 'Fulfilled'
GROUP BY o.order_id HAVING COUNT(DISTINCT l.category) > 1 ORDER BY o.order_id;
GO

-- 08. Measure missing customer coverage
-- Keep only missing customer IDs in the December fulfilled cohort.
SELECT COUNT(*) AS guest_orders, COALESCE(SUM(sales_cents), 0) AS guest_sales_cents
FROM #case_facts WHERE status = 'Fulfilled' AND customer_id IS NULL
AND order_day >= '2026-12-01' AND order_day < '2027-01-01';
GO

-- 09. Report refund destinations
-- Group matched refund events by the order's status to see where cash was returned.
SELECT o.status, SUM(p.cents) AS refund_cents FROM #case_orders AS o
JOIN #case_payments AS p ON p.order_id = o.order_id WHERE p.event_type = 'Refund'
AND p.event_day >= '2026-12-01' AND p.event_day < '2027-01-01'
GROUP BY o.status ORDER BY o.status;
GO

-- 10. Classify capture exceptions
-- Test zero captures first, then compare the remaining rows with the order sales value.
SELECT order_id, CASE WHEN captured_cents = 0 THEN 'Unpaid'
    WHEN captured_cents < sales_cents THEN 'Short' ELSE 'Excess' END AS capture_issue
FROM #case_facts WHERE status = 'Fulfilled' AND captured_cents <> sales_cents ORDER BY order_id;
